# 01. How WhatsApp Works

**Source:** [System Design Interview: Design WhatsApp](https://newsletter.systemdesign.one/p/whatsapp-system-design) - Neo Kim & Hayk Simonyan, #106, Dec 2025
**Coverage:** Free preview only. Cuts off at "The Online/Offline Control with Presence Server".

## The problem

Real-time 1:1 and group chat over unreliable mobile networks. The hard part is not the happy path, it is everything that happens when the recipient is offline, on a flaky connection, or on three devices at once.

Requirements the article scopes to:
- 1:1 text, group chats up to 100 participants
- Offline messages queued for 30 days
- Media attachments, delivery/read receipts, presence + "last seen"
- Under 500ms delivery when online, guaranteed delivery, minimal server-side retention

## Numbers

| Metric | Value |
|---|---|
| Registered users | 1B (real WhatsApp: 2B+) |
| DAU | 500M |
| Peak concurrent connections | 50M |
| Messages/day | 10B (500M x 20) |
| Avg throughput | ~115k msg/s |
| Peak throughput | 350k-500k msg/s (3-5x avg) |
| Message size w/ metadata | ~1KB |
| Raw daily storage | 10 TB/day, 3.6 PB/year |
| Actual active storage | 400-500 TB (most messages are deleted after delivery) |
| Peak bandwidth | ~500 GB/s (50M conns x 10KB/s) |

The storage insight is the interesting one: messages are transient. They are cleared from the server seconds after delivery. Only undelivered messages (30d) and the ~10% of users keeping server-side history persist.

## Architecture

```
Mobile client
  |  WebSocket (persistent, sticky)
Load balancer (L4, sticky sessions)
  |
Chat servers  <---> Redis (user->server connection registry, presence)
  |
Message queue (Kafka/RabbitMQ)   -- decouples ack from persistence
  |
Message storage service --> Cassandra/DynamoDB (messages)
                            PostgreSQL (users, groups)
  |
Blob storage (S3) + CDN     -- media, direct upload via pre-signed URL
Notification service        -- APNs / FCM for offline users
Presence service            -- heartbeats, publishes presence changes
Service registry (Consul)   -- chat servers self-register + health check
```

Key point: the chat server acks the sender **immediately**, then pushes to the queue asynchronously. Delivery and persistence are off the critical path.

## Key mechanisms

**Why WebSockets, not polling.**
- Polling: wastes bandwidth; a message arriving right after a poll waits a full interval.
- Long polling: better, but every message costs an HTTP handshake and connection churn. At scale the servers spend more time on connection lifecycle than on delivery.
- WebSockets: one persistent bidirectional connection, overhead paid once at app open.
- Cost: needs L4 load balancing (L7 LBs are built around HTTP), and each open connection holds memory.

**Zombie connections.** Client pings every 30s, server pongs. No heartbeat for 60s = connection assumed dead and closed. Without this, backgrounded apps accumulate as idle connections holding socket buffers forever.

**Service discovery.** Chat servers register with Consul on boot (name, instance ID, `/health`, metadata like region + capacity), heartbeat every 10s, marked unhealthy after 3 consecutive failures / 30s. The LB queries Consul and watches for changes. The alternative (hardcoded IPs) breaks the moment instances become ephemeral.

**Data placement by access pattern.**
- Users, groups -> PostgreSQL (relational, low volume)
- Messages -> Cassandra/DynamoDB (billions of writes/day, simple query: by conversation + timestamp)
- Connection registry + inbox -> Redis (microsecond lookups vs millisecond DB reads; this is on every routing decision)

**Media never touches the chat server.** Client `POST /api/media/upload` with type+size, server returns a pre-signed S3 URL valid 1h plus a `media_id`. Client uploads directly. Only the `media_id` flows through the message path.

**Client-generated message IDs.** Every send carries a `client_message_id`; the server acks with that ID plus its own `message_id`. This is what makes retries safe: the client can resend without producing duplicates.

**Three-stage status.** `message_ack` (server received) -> `delivery_ack` (recipient device received) -> `read_receipt` (recipient opened the chat, batched over a list of message IDs). Each is a separate client->server frame.

## Trade-offs worth naming in an interview

- Sticky sessions keep a user pinned to one chat server, which simplifies routing but makes rebalancing and deploys harder.
- WebSocket memory cost per connection is the price of sub-500ms delivery.
- Group cap of 100 is a fan-out decision, not a product one: a server-side fan-out to N members per message is O(N) work on the hot path.
- Consul is another HA system to operate; the alternative is worse.

## Behind the paywall

Presence server design, offline delivery queues, multi-device sync, and the full media pipeline. The teaser lists these as Part 1 content, so there is a Part 2 as well.

## Takeaways

1. Ack fast, persist async. The queue between chat server and storage is what keeps p99 send latency low.
2. Message storage is a delivery buffer, not an archive. Deciding that up front cuts the storage estimate by an order of magnitude.
3. Idempotency comes from client-generated IDs, not server-side dedup.
4. Anything large (media) bypasses the application tier entirely via pre-signed URLs.
