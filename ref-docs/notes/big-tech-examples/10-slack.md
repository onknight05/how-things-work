# 10. How Slack Works

**Source:** [Slack Architecture](https://systemdesign.one/slack-architecture/) - Neo Kim, May 2023, ~7,900 words
**Coverage:** Full article, free (this one is on the blog, not the paywalled newsletter). The most detailed piece in the whole list.
**License:** CC BY-NC-ND 4.0 - attribution required, backlink the original.

## Scope

Slack is workspaces -> channels -> users. A hybrid of email and IRC because chat messages persist. Slack sends billions of messages daily. Traffic is business-hours shaped: active 09:00-17:00 weekdays, peak 11:00-14:00.

**Interview parameters used:**

| Question | Answer |
|---|---|
| DAU | 10 million |
| Read:write | 10:1 |
| Peak concurrent users | 7 million |
| Max users per channel | 10,000 |
| Max users per workspace | 200,000 |
| Organizations | ~500,000 |
| Clients | mobile, desktop, web |
| History persisted | yes |
| Distribution | global, >50% traffic outside US |
| Usage | 2h/weekday per active user, 10h/weekday per client connection |

**Functional requirements:** real-time 1:1 and channel messaging; persisted messages in chronological order preserving total order; media files; presence status; each message received **at most once**.

## Capacity

| Metric | Calculation | Total |
|---|---|---|
| Writes/day | | 1B |
| Write QPS | | 12k |
| Read QPS | 10:1 ratio | 120k |
| Storage/day | 12k msg/s x 100 B x 86,400 | 100 GB/day |
| Storage 5y | 100 GB x 5 x 300 | 150 TB |
| Ingress | 12k x 100 B | 1.2 MB/s |
| Egress | 120k x 100 B | 12 MB/s |

Replication factor >= 3. Cold-store archiving and TTL deletion for old messages.

Note: **most network traffic is actually transient presence-status events**, not chat messages. The capacity math above understates the real load.

Handy rule from the article: **1 million requests/day = 12 requests/second.**

## API

Split into **web API** (HTTP: send messages, login, create channels; OAuth tokens for private channels) and **real-time API** (WebSockets: typing indicators, message delivery, presence).

Slack runs **dedicated real-time API endpoints per service** (typing indicators separate from presence, etc.) for reliability and failure isolation.

WebSocket limitations acknowledged: compatibility problems with existing web infrastructure, since firewalls and load balancers are built around HTTP. Alternative mentioned: HTTP/2 + Server-Sent Events, which multiplexes several SSE streams and client requests over one TCP connection.

**Publish a message:** `POST /chat/:channel-id` with a JSON body. Server responds 200 with the message timestamp (`ts`) and sanitized links.

**Initial screen:** client POSTs to log in; server returns a **snapshot** - a keyframe of team state (users, profiles, channels, membership) - plus the WebSocket URL. The client should lazy-load the snapshot partially.

**Typing indicator:** a tiny frame over the WebSocket, `{user, type: "typing", channel}`.

### Pagination: cursor, not offset

**Offset pagination** needs `SELECT COUNT(*)` for the page count plus `LIMIT 20 OFFSET 40`. Advantages: user sees total pages and current position, can jump to a page, trivial to implement. Disadvantages that disqualify it for chat: the database must read and discard every skipped row, and the page window is unreliable under high write frequency, producing duplicates or skipped messages.

**Cursor pagination:** pick a sequential unique column. Query `LIMIT count+1` - the extra record is not returned but its ID becomes the next cursor. **Base64-encode the cursor** so the client cannot infer the next record and so the server can embed supplemental information, which also lets different endpoints use different pagination schemes behind one interface.

```sql
SELECT * FROM chat
WHERE channel_id = %channel_id AND created_at <= %cursor
ORDER BY created_at DESC
LIMIT %limit;   -- limit = count + 1
```

Cursor is empty on the last page. Limits: needs a unique sequential column, and no jump-to-page.

## Database

Read-heavy. **MySQL**, chosen for mature technology, relational discipline, strong tooling, and a large talent pool. Configured as **eventually consistent, favoring availability over strong consistency**.

Emojis stored in a **JSON column** on the `chat` table rather than a separate table, with a write-behind cache.

**Shared channels** (bridging multiple organizations) store a single copy of the data; access requests route to the shard hosting that channel.

**Shard key is `channel_id`.** A "channel" in Slack is an abstract identifier assigned to a user, team, or regular channel. Sharding by `channel_id` spreads load and reduces hot spots, but it makes teams less isolated and forces **scatter-gather** for org-wide queries, so you need noisy-neighbor protection.

**CQRS**: reads to followers, writes to the leader. High performance and availability at the cost of stale reads; add read-your-writes semantics on top for strong consistency where needed.

## Architecture evolution

### Prototype

Client-server. Chat service does CRUD against the chat database; media to object storage with links in the DB. Gateway server broadcasts to subscribed clients over WebSocket.

Flow:
1. Client POSTs to web API to authorize
2. Server returns workspace snapshot + WebSocket URL
3. Client sends a message over HTTP to the chat service
4. Chat service persists it and delegates to subscribed gateway servers over HTTP
5. Gateway server broadcasts over WebSocket

Clients connect to the nearest data center via **GeoDNS**.

**The snapshot problem:** snapshot size grows linearly with users and can reach tens of megabytes for large organizations. This is the defining scaling problem of Slack's client bootstrap.

A **metadata store** holds the chat-shard mapping and must be queried before every data access. Active-active replication across data centers gives multi-leader HA, high dev velocity, easy debugging, and easy shard addition - at the cost of single-host scaling limits, an inflexible data model, hot spots and re-sharding difficulty, availability coupled to specific shards, and operational complexity.

### Minimum viable product

The requirements amount to **atomic broadcast**:
- **validity** - every user eventually receives every published message
- **integrity** - each user receives a message at most once
- **total order** - all users receive messages in identical order

Atomic broadcast is equivalent to consensus, and consensus in general is impossible. **The key to building Slack is relaxing one of these constraints** - specifically dropping an end-to-end property, chosen based on requirements and usage patterns.

Components introduced:
- **Real-time platform**: both sender and receiver hold WebSocket connections to it.
- **Gateway server**: stateful, in-memory, maps `channel_id` -> client connections, holds a little recent chat history. Built on the **actor model** - each actor is an extremely lightweight object with an event handler; a thread is assigned to an actor only while processing a message, then released to the next actor.
- **Edge proxy (Envoy)** between gateway and client for SSL termination and WebSocket proxying. **Consistent hashing** maps channels to gateway servers. **Hot restarts** avoid dropping connections during cluster changes. Gives passive health checking via outlier detection and panic routing for traffic spikes.
- **Snapshot service**: an application-level edge query engine backed by a cache, serving the bootstrap payload. Returns a slimmed-down payload. Supports quick-switcher autocomplete. Uses **ARC** (adaptive replacement cache) eviction. Handles ~1M queries/second.

**Snapshot service details worth noting:**
- Clients cannot write to it. Only the gateway server and chat service update it on new events.
- A team's snapshot stays warm as long as at least one user from that team is connected; the cache flushes when the last user disconnects.
- It is **prewarmed** via pub/sub on the real-time platform so the first user of a team does not eat a cold cache.
- Each data object is stored once with references, to save memory.
- **Just-in-time annotation**: it predicts what the client will ask for next and pushes it in the same response. Example: send an inactive user's metadata along with the message that mentioned them, since no other client is likely to have it cached.
- Circuit breaker: reject incoming traffic when upstreams show rising failure rates.

**Message deduplication:** the **client** salts received messages with a random unique token stored per message to avoid displaying duplicates. The **server must not** dedupe, because a user may legitimately send the same message twice.

**Viewport-scoped subscriptions:** push updates only for channels and users currently visible in the client's viewport; the client changes subscriptions as the user navigates.

Pub/sub is built on the real-time platform's dispatcher service and endpoint store. **Kafka is deliberately not used** here, to reduce operational complexity.

### Scaling

- **Vitess** for sharding MySQL. Encapsulates shard routing so application code stays oblivious to data distribution; makes re-sharding and merging trivial. Replaces leader-leader with a **single leader + orchestrator** for automated failover, per-table sharding policies, semi-synchronous replication, and automatic re-sharding.
- **Job queue** (Redis Streams or Kafka) for deferrable work like search indexing.
- **Consul** service registry for self-registration and automated cluster repair.
- Search database (Apache Solr) sharded by `channel_id` too.
- Snapshot service deployed to multiple edge data centers with **team affinity** - route all users of a team to the same instance for cache efficiency. Edge proxy load balances with consistent hashing on `channel_id`.

**Cross-data-center publish:** an **endpoint store** maps `{channel_id: set(data_center_id)}`. Messages are published only to data centers that actually have subscribers, which is what keeps cross-DC bandwidth sane.

1. Client POSTs to the chat service web API
2. Chat service persists and delegates to the dispatcher
3. Chat service updates the snapshot service
4. Dispatcher queries the local endpoint store for subscribed data centers
5. Dispatcher broadcasts over HTTP only to those peer data centers
6. Peer dispatcher queries its local endpoint store for subscribed gateway servers
7. Gateway server fans out over WebSocket to its subscribed clients

CRDTs are named as the alternative to cross-DC subscription, avoiding cross-DC requests at the cost of latency.

## Deep-dive topics

**Message ordering.** Server timestamps fail due to clock skew and network delay. Client timestamps fail due to wrong clocks and sync difficulty. Snowflake IDs still suffer clock skew. The right answer: **precise timestamps do not matter, only causality does**, so use a **logical clock** (Lamport or vector clock). Concretely, annotate each message request with an incremented count of the last message response the client received.

**Presence.** The majority of Slack events are presence changes. Implemented via pub/sub. The client displays presence **only for users currently in the viewport**.

**Low latency.**
- Client stores the last sync timestamp so the snapshot can update incrementally; service workers fetch only the delta.
- Session objects loaded asynchronously in parallel.
- Media URL hashcodes shared with clients to cut bandwidth.
- Mobile loads a single channel first, others in the background.
- JSON events can be replaced with **Thrift** for maintainability and performance.
- **libchat** - an internal local-cache service. On desktop it runs as a separate process so the client can query a local cache instead of the network. Cannot run on web (no native code injection), so web clients hit the edge snapshot service instead. Because all component communication goes through libchat, they can experiment with protocols and wire formats by changing one codebase.

**High availability.** An organization reconnecting after an outage is a thundering herd. Countermeasures: the in-memory snapshot service absorbing load, **jitter on client reconnect intervals**, partitioning stateful services by `channel_id`, active-active load balancers, rate limiting per service and endpoint (drop requests past memory/connection/throughput thresholds), load testing with locust to find service limits, and self-healing cluster orchestration.

**Fault tolerance.** A draining mechanism routes users to a working data center on DC failure. Dead letter queue for chat-database write errors. The gateway server keeps an in-memory queue of uncommitted transient events and replays them on failure; queue depth is a health signal.

**Other.** Unread counts and reactions via distributed counters. Push notifications via APNs/FCM, with a **bloom filter** to space-efficiently prevent duplicate notifications. Last-read offset stored server-side (`last seen` timestamp) rather than client-side, because the same user has multiple devices.

**Clients.** Desktop = ElectronJS, web = React, mobile = React Native or native.

**Security.** Static code analysis (Checkmarx, Semgrep) in CI.

## The article's own summary

> Optimality is contingent and should be adapted with growth. It is crucial to identify the end-to-end part of the problem to build a distributed system.

## Takeaways

1. Atomic broadcast is consensus, consensus is impossible, so a working chat system is defined by **which guarantee you chose to relax**. That is the single best framing in this whole collection.
2. Slack's real scaling problem was not messages, it was the **bootstrap snapshot** and **presence events**. Both are "everything else" traffic, not the headline feature.
3. Dedupe on the client, never the server. The server cannot distinguish a retry from an intentional repeat.
4. Causality beats timestamps. Logical clocks are the correct answer for ordering in a distributed chat.
5. Viewport-scoped subscriptions and JIT annotation are two cheap, high-leverage tricks for cutting client-server chatter.
6. Consistent hashing on `channel_id` appears at three layers: gateway routing, snapshot service routing, and database sharding. One shard key, applied consistently, simplifies everything.
