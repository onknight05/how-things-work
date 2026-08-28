# 13. How Tinder Works

**Source:** [How Tinder Scaled to 1.6 Billion Swipes per Day](https://newsletter.systemdesign.one/p/tinder-architecture) - Neo Kim, #40, Mar 2024
**Coverage:** Full article, free. Includes references.

Written as a story about Kenji moving from Okinawa to Sydney. The narrative is a wrapper; the architecture underneath is solid.

## 1. Profiles and platform

- User information in a key-value database, **Amazon DynamoDB**. **DynamoDB Streams** pushes table changes out to other systems automatically (change data capture).
- User info is also pushed to a message queue to update the **location index**.
- Public APIs through an **API Gateway**: single entry point, authorization, security rules.
- **~500 microservices** communicating through a **service mesh**.

## 2. Finding nearby people: S2 and Hilbert curves

Finding nearby users from raw latitude/longitude is hard.

**Why not an even grid?** Hot shards. Ocean grid cells are empty; big-city cells are overloaded. A hot shard is excessive load on one partition.

**They use Google's S2 library.** S2 is a square-shaped hierarchical geospatial indexing system:

- Divides Earth's surface into cells on a flat grid, each with a unique **64-bit integer** ID
- Users physically close to each other land in the **same database shard**, so a nearby-users query hits few shards
- **Hierarchical**: cell size ranges from square centimeters to square kilometers
- Supports finding a cell from lat/long, and finding a cell's neighbors
- Used both to recommend people in real time **and** to shard the location database

**Hilbert curve** is the underlying idea: a line that covers every point in a square by folding and looping. Two points close on the curve are close in physical space, so it **preserves spatial locality**. Each small Hilbert curve is an S2 cell; four adjacent cells form a bigger cell; a quadtree (four children per node) represents the 2D curve.

**The query:** ask the S2 index for the shards near a location, query those shards **in parallel**, then filter by user preferences. On average **3 shards** cover a 160km radius.

## 3. Location changes and the ordering bug

Tinder Passport lets a user change location. That means: add the user to the new location index, remove from the old. **These operations are not atomic.**

The failure they hit: Kenji changes location to Sydney, then immediately changes back to Okinawa. The two updates are processed **out of order**, so his data still points to Sydney.

**Fix: Apache Kafka.**
- Route the same user's data to the **same Kafka partition** (partition key = user)
- Consumers acquire locks on partitions to avoid contention
- This gives a FIFO queue with **ordering guarantees** at high throughput
- Kafka is **checkpointed** so processing resumes after a crash

This is a clean, concrete example of why partition keys matter: ordering is only guaranteed within a partition, so anything requiring ordered processing must be keyed consistently.

## 4. Matching

- Swipes go into a data stream, **Amazon Kinesis**
- **Match workers** read the stream and check the **Likes cache** (who this user has liked) for a reciprocal like
- On a match, notify both users in real time over **WebSockets**
- **Disliked profiles are written to S3** and used for analytics to improve recommendations

## 5. Hot shards, and how they handled them

**The problem:** shard load is measured by unique users per shard, and users within a shard are usually in the same time zone. Peak traffic differs by location, so traffic across shards is unbalanced by construction.

**Three fixes:**

1. **Randomly assign many shards to the same physical server.** One shard per server would make the imbalance worse. Mixing shards from different time zones on one box averages out the peaks.
2. **Redis cache with the cache-aside pattern** - check cache, fall back to DB on miss, populate cache. Since most Tinder operations are reads, this solves the **read** hot-shard problem.
3. **Rate limiting** handles the **write** hot-shard problem.

Plus exponential backoff with jitter on failure, and a periodic background job to synchronize data stores.

Scale: 1.6 billion swipes/day, ~26 million matches/day.

## S2 vs H3 (compare with note 15, Uber)

Tinder uses **S2** (square cells, Google); Uber uses **H3** (hexagonal cells, Uber). The difference that matters: with hexagons, every neighboring cell is the same distance from the center, so distance measurement is simple. With squares, some neighbors share an edge and others share a vertex, so distance needs extra coefficients. Uber cares more because ETA-sorted proximity is their core product; Tinder mostly needs "within 160km", where the difference matters less.

## Takeaways

1. Geosharding by a space-filling-curve index (S2/H3) is the standard answer for proximity search, and it solves the hot-shard problem that a naive lat/long grid creates.
2. **Ordering bugs come from unkeyed queues.** Route by entity ID to a single partition and the problem disappears.
3. Time-zone-correlated load is a real hot-shard cause. Randomizing shard-to-server assignment is a cheap fix.
4. Read hot shards -> cache. Write hot shards -> rate limit. Different problems, different tools.
5. CDC via DynamoDB Streams keeps the location index in sync without dual writes in application code.

## References from the article

- Geosharded Recommendations Parts 1-3 (sharding approach, architecture, consistency)
- Taming ElastiCache with Auto-discovery at Scale
- Powering Tinder - The Method Behind Our Matching
- AWS re:Invent 2017: Tinder and DynamoDB (DAT328)
- How we built the Tinder API Gateway
- Geometry on the Sphere: Google's S2 Library
