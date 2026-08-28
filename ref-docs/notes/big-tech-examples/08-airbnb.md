# 08. How Airbnb Works

**Source:** [System Design Interview: Design Airbnb](https://newsletter.systemdesign.one/p/airbnb-system-design) - Neo Kim & Hayk Simonyan, #113, Jan 2026
**Coverage:** Free preview. Cuts off right at the data model, before the concurrency deep dive - which is the actual heart of the problem.

## The problem in one sentence

Two users click "Book" on the last room in the same second. Your API does a `SELECT` availability check, both see the room as free, and you charge two cards for one room.

> That's not a bug. That's the default outcome if you don't design it correctly.

## Clarifying questions

Scale (how many hotels, how many rooms, single chain or platform), payment timing (at booking or check-in), booking channels (web/mobile/phone), cancellation policy, **overbooking** (hotels typically allow 5-10%), and dynamic pricing.

## Requirements

**Functional:** hotel/room-type admin CRUD with pricing and inventory; search by location, dates, guests, price, amenities; book/view/cancel with no double bookings; payment gateway integration with graceful failure; notifications.

**Non-functional:**
- **Strong consistency** on inventory. Non-negotiable.
- High concurrency: thousands of users hitting the same hotel at once.
- Search < 500ms, booking confirmation in 2-3s.
- 99.9%+ uptime, horizontal scalability.

## Back of the envelope

Anchored on Booking Holdings' reported 1.1B room nights in 2024.

**Writes:**
- 1.1B room nights / 2 nights per booking = 550M bookings/year
- 550M / 365 = **1.5M bookings/day**
- 1.5M / 86,400 = **~17 bookings/second**

**Reads:** ~516.5M visits/month, 7.56 pages/visit
- 516.5M / 30 = 17M visits/day -> ~200 visits/second
- ~5 backend reads per visit -> **~1,000 read QPS**

**The key ratio: ~1,000 reads/s against ~17 writes/s.** Optimize hard for reads, keep writes strictly consistent.

**Storage:**
- 1.1B room nights at 70% occupancy = 1.57B room nights of capacity/year
- 1.57B / 365 = 4.3M rooms; at 50 rooms/hotel = **~85,000 hotels**
- Inventory rows = 85,000 hotels x 10 room types x 730 days (2y horizon) = **~620M rows**
- At ~100 bytes/row = **62 GB raw**, but with indexes (2-3x) plus reservations/hotels/guests tables: **500 GB+ total**

So you need a real sharding and indexing strategy even though the write rate is trivially low.

## Architecture

```
Web / mobile  +  CDN (static assets, hotel photos)
        |
   API Gateway  (auth, rate limiting, routing, LB)
        |
 +------+------+------+------+------+------+
 |      |      |      |      |      |      |
Hotel  Rate  Reservation Payment Notification Search
Svc    Svc      Svc       Svc       Svc       Svc
                 |                             |
        PostgreSQL (ACID)                Elasticsearch
             Redis (hot data)
```

- **Hotel Service** - hotel/room info, mostly static, heavily cacheable
- **Rate Service** - pricing by date, dynamic pricing
- **Reservation Service** - booking logic, inventory checks, create/cancel. Where concurrency lives.
- **Payment Service** - gateway integration, updates reservation status
- **Notification Service** - email/push
- **Search Service** - Elasticsearch for full-text, geospatial, filtering

## The critical architectural decision

**Reservation and inventory data live in the same database.**

This lets you use **local ACID transactions** instead of distributed transactions. Service-level separation at the application layer, shared data for tightly coupled entities.

The alternatives and why they lose:
- **2PC**: strong consistency, but adds latency, blocking, and a coordinator whose failure stalls the system.
- **Saga**: avoids locking but introduces eventual consistency, compensating actions, and complex failure handling. "Eventually consistent" in a booking flow means angry users.

At ~17 write TPS the complexity is simply not justified. Neither a pure monolith (hard to scale/deploy independently) nor full microservices with separate databases (distributed transaction problems that do not exist at this traffic level) is right. Service separation with shared transactional data for coupled domains is the pragmatic middle.

Each service scales independently: Hotel Service might need 10 instances for search traffic while Reservation Service needs 3.

## API design

```
GET    /v1/hotels/{id}
POST   /v1/hotels                       (admin)
PUT    /v1/hotels/{id}                  (admin)
DELETE /v1/hotels/{id}                  (admin)

GET    /v1/hotels/{id}/rooms/{id}
POST   /v1/hotels/{id}/rooms            (admin)
PUT    /v1/hotels/{id}/rooms/{id}       (admin)
DELETE /v1/hotels/{id}/rooms/{id}       (admin)

GET    /v1/reservations                 (user history)
GET    /v1/reservations/{id}
POST   /v1/reservations                 <-- carries an idempotency key
DELETE /v1/reservations/{id}

GET    /v1/search?location=&checkIn=&checkOut=&guests=&beds=&priceRange=
```

**The critical detail:** `POST /v1/reservations` includes a `reservationId` **generated on the frontend** as an idempotency key. This is what stops a double-click from creating two bookings.

## Behind the paywall

The data model, and then everything that matters: handling concurrency (pessimistic vs optimistic locking, unique constraints on the inventory table), scaling, and failure/edge cases. The preview sets up the double-booking problem in detail and then charges you to see the answer.

## Takeaways

1. Do the arithmetic before choosing an architecture. 17 writes/second is the number that rules out sagas and 2PC.
2. "Read-heavy with a tiny but strictly-consistent write path" is a common shape. Cache and index aggressively on one side, use plain ACID on the other.
3. Co-locating tightly coupled data in one database to preserve local transactions is a legitimate design choice, not a failure of microservice purity.
4. Client-generated idempotency keys belong in the request body of any create operation a user can double-click.
5. Storage math matters even at low write rates. 620M inventory rows come from the date dimension, not from traffic.
