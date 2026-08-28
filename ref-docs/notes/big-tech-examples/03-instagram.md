# 03. How Instagram Works

**Source:** [How Instagram Scaled to 2.5 Billion Users](https://newsletter.systemdesign.one/p/instagram-infrastructure) - Neo Kim, #49, Jun 2024
**Coverage:** Free preview only. Cuts off at section 3, "Performance".

## The problem

Instagram pivoted from a location check-in app to photo sharing and hit 30M users in under two years. Vertical scaling got expensive fast; horizontal scaling solved the immediate crunch but introduced three new problems:

1. **Resource usage** - more servers, but each one underutilized. Throughput per server was low, so hardware was wasted.
2. **Data consistency** - data centers worldwide, and consistency across them is hard.
3. **Performance** - Python on the app servers means processes, not threads, because of the GIL.

## How they solved each

### 1. Resource usage: make the code cheaper, not the hardware bigger

- Rewrote hot, stable functions in **Cython and C/C++**. Fewer CPU instructions per task means more users per server. They explicitly chose "run better code" over "buy better hardware".
- **Shared vs private memory.** The number of Python processes per server is capped by available memory. Each process has private memory plus access to shared memory. They moved data objects that only need one copy from private into shared memory, which raised the process count per box.
- Deleted unused code to shrink the in-memory code footprint.

### 2. Data consistency: geo-partitioned Cassandra + Akkio

The feed runs on **Cassandra**. Naive approach is one global cluster with nodes in every data center, synced eventually. That makes cross-continent latency and consistency both bad.

Instead:

- **One Cassandra cluster per continent.** European user data lives in the EU cluster, US data in the US cluster. Replica count is decoupled from data-center count.
- **One replica in another region** for disaster readiness, with quorum routing at the cost of some extra latency.
- **Akkio** for optimal data placement: it splits data into logical units with strong locality and knows when and how to move data to keep it near its user.

Request routing through the global load balancer:

1. User request arrives at the app; the app does not know the user's cluster.
2. App forwards to the **Akkio proxy**.
3. Akkio proxy checks the cache layer.
4. On cache miss it queries the **location database** (small dataset, replicated to every region).
5. Proxy returns the user's cluster location.
6. App queries that Cassandra cluster directly.
7. App caches the mapping for future requests.

Akkio lookups cost ~10ms, which is tolerable.

**Migration when a user relocates.** An access-database counter tracks accesses per region per user (region derived from IP). Every request through the Akkio proxy increments it. When the counter passes a threshold, Akkio migrates that user's data to the new continent's cluster. This handles "user moved to another country and settled there" without a manual process.

### 3. PostgreSQL for the relational data

User info, friendships, and photo metadata live in PostgreSQL. Read-heavy workload, so: **leader-follower replication**, writes to the leader, reads to the follower in the same data center.

## Behind the paywall

Section 3 (Performance) - presumably the GIL workarounds, async work, and whatever they did about Python process overhead. Also any discussion of the photo/media pipeline itself.

## Takeaways

1. When you cannot scale up and scaling out is wasteful, the third option is making each request cost fewer instructions. Cython on hot paths is unglamorous and it worked.
2. Shared memory is a real capacity lever for multi-process runtimes, not a micro-optimization.
3. "Number of replicas != number of data centers" is the key insight in the Cassandra design. Global replication is the default and it is usually wrong.
4. A dedicated data-placement service (Akkio) with a cached lookup path lets you keep data local without making the application aware of geography.
5. Access counters plus IP-derived region gives you automatic, lazy data migration. No user action, no ops ticket.
