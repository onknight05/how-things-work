# 06. How Cloudflare Scaled Postgres

**Source:** [How Cloudflare Was Able to Support 55 Million Requests per Second With Only 15 Postgres Clusters](https://newsletter.systemdesign.one/p/postgresql-scalability) - Neo Kim, #32, Jan 2024
**Coverage:** Full article, free. Includes references.

## The setup

Cloudflare serves ~20% of internet traffic at 55M HTTP requests/second, and the metadata behind it runs on **15 PostgreSQL clusters** (a cluster = a group of DB servers). Postgres stores service metadata and handles the OLTP workload.

The hard problem is **multi-tenancy**: many tenants with wildly different load profiles sharing a cluster. A tenant is an isolated data space for a user or group.

## The six techniques

### 1. Resource usage - PgBouncer in front of Postgres

Postgres connections are expensive because **each connection is a separate OS-level process**. Clients compete for them. Every tenant has a different workload, so there is no single global throttle value that works. Throttling misbehaving tenants by hand does not scale, and once an expensive query reaches the database server it is hard to isolate.

**PgBouncer** sits in front as a TCP proxy holding a pool of Postgres connections. Tenants connect to PgBouncer, never to Postgres directly. This:
- caps total Postgres connections, preventing connection starvation
- avoids constant open/close cost via persistent connections
- gives them a place to throttle expensive tenants **at runtime**

### 2. Thundering herd

When an application is redeployed its state is reinitialized, and it opens many connections to the database at once. Many tenants doing this concurrently is a thundering herd that degrades the whole cluster.

Same tool, different use: PgBouncer throttles the number of connections a specific tenant can create.

### 3. Performance - bare metal, and HAProxy

They do **not** run Postgres in the cloud. Bare metal, no virtualization.

Traffic path: **PgBouncer -> HAProxy (L4) -> primary + read replicas**. HAProxy load balances across the primary and secondaries.

### 4. Concurrency - TCP Vegas for throttling

Performance degrades when many tenants issue concurrent queries. They apply the **TCP Vegas congestion avoidance algorithm** to database traffic:

- Sample each tenant's transaction round-trip time to Postgres.
- Grow the connection pool as long as RTT does not degrade.
- Back off when it does.

This throttles traffic **before** resource starvation happens rather than reacting to it. Borrowing a network congestion algorithm for database connection management is the clever bit.

### 5. Ordering queries - priority queues at the proxy

Queries are ranked in queues at the PgBouncer layer, ordered by **historical resource consumption**. Expensive queries get pushed to the back.

Priority queueing is enabled **only during peak traffic**, so in normal conditions a heavy query never starves forever.

Result: most queries see better latency. Tenants issuing expensive queries see worse latency at peak. That is the intended trade.

### 6. High availability - Stolon

**Stolon** is the cluster manager. It replicates data across Postgres instances, elects leaders, and performs failover during peak traffic.

Topology:
- Each cluster is **3 database servers in one region**
- Clusters are replicated across **2 regions**
- Writes go to the primary region
- Async replication to the secondary region
- Reads served from the secondary region

Supporting practices:
- Proactive connectivity testing between components to find network partitions
- Chaos testing for resilience
- Extra network switches and routes to avoid partitions
- **pg_rewind** to resynchronize a primary that comes back online after a failover, by replaying the writes it missed

They run 100+ database servers including replicas, backing DNS Resolver, Firewall, and DDoS Protection.

## The meta-lesson

The article's own summary: they use "a combination of OS resource management, queueing theory, congestion algorithms, and even statistics" for Postgres scalability.

Note what is **not** in the list: sharding, a rewrite, or a move to a distributed SQL engine. 55M req/s of edge traffic on 15 Postgres clusters is achieved almost entirely through connection management and admission control.

## Takeaways

1. The scaling bottleneck for Postgres at multi-tenant scale is connections, not queries. Fix the pool before you shard.
2. Once a bad query reaches the database it is too late. All the leverage is in the proxy layer in front of it.
3. Congestion control algorithms transfer cleanly from networks to any shared resource with measurable RTT.
4. Priority queueing only at peak is a nice detail: it gets the benefit without the starvation.
5. Bare metal is still a legitimate answer when you need predictable database performance.

## References from the article

- Cloudflare: Performance isolation in a multi-tenant DB environment (Vignesh Ravichandran)
- An introduction to Stolon: cloud-native PostgreSQL high availability
- Open sourcing our fork of PgBouncer
- PostgreSQL pg_rewind documentation
