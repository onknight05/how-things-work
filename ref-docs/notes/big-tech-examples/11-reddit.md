# 11. How Reddit Works

**Source:** [How Reddit Works](https://newsletter.systemdesign.one/p/reddit-architecture) - Neo Kim, #76, Jul 2025
**Coverage:** Free preview. Covers post submission and lists (ranking + voting). Cuts off at "3. Comments".

## The setup

2005, two students, pivoted from a food-ordering idea to a social network. Ran the whole site on a single machine with accounts, posts, subreddits, and comments in **Postgres**. Then app server and database were split onto separate machines.

Two problems that split did not solve:

1. **Scalability** - a single database and monolithic codebase became the bottleneck under explosive growth.
2. **Latency** - popular posts get many votes and comments, and there was massive delay showing the latest data.

100M daily users today.

## 1. Post submission

More app servers behind a load balancer. Database scaled vertically for I/O, then **partitioned** to scale writes once vertical scaling hit its hardware ceiling.

But a new post is an **expensive** operation: it touches the posts, subreddits, and accounts tables, and each submission runs rate-limit checks and spam filters.

So: a **job queue**.

1. Enqueue a message per new post
2. A processor pulls the job asynchronously
3. It handles the post and updates the databases

The user-facing write becomes an enqueue.

## 2. Lists (the front page and each subreddit)

Every subreddit and the front page is an ordered list of posts:

```sql
SELECT * FROM posts ORDER BY hot(upvotes, downvotes);
```

`hot` is a custom ranking function over upvotes and downvotes.

**Problem:** running this against the database repeatedly is expensive and slow.

**Fix, layer 1 - cache the list.** Store the list of **post IDs plus their rank** on the cache server. The cache acts as a **denormalized index of posts**, making lookup by primary key trivial. Read replicas added for read scaling.

**Fix, layer 2 - precompute.** A single post belongs to many lists. So each list is **precomputed via a job queue** and the result stored in cache. Popular lists are also stored in **Cassandra** for durability.

## Voting, and the lock contention story

This is the best part of the article.

Voting changes list order, and voting is expensive: it must invalidate the cache and update the posts, comments, and accounts tables. So voting also goes through a job queue:

1. Enqueue the vote
2. A processor pulls it asynchronously
3. It invalidates the cache and updates the databases

The cache update is an atomic **read-mutate-write**. With many processors handling votes on the same post concurrently, that is a race condition. So they added **locks**, using **ZooKeeper** for high availability.

**Then it got worse.** Lock wait time exploded at peak traffic - a user's vote could sit in the queue for **hours** before being processed. And adding processors made it worse, not better, because more processors meant more contention for the same popular post's lock.

**The fix: partition the queue.** Votes go into different queues based on the **subreddit** of the voted post. `subreddit_id mod N` picks the queue (3 queues -> mod 3). Different processors handle different queues, so fewer processors compete for the same lock.

Result: they scaled with the **same number of processors** by removing the contention, not by adding capacity.

## Behind the paywall

Section 3, comments - which is Reddit's other genuinely hard problem (deeply nested comment trees, sorting, and lazy loading of large threads).

## Takeaways

1. When a write touches many tables and runs expensive checks, the user-facing operation should be an enqueue and nothing more.
2. Caching a **list of IDs with ranks** rather than the objects themselves turns an ORDER BY over a large table into a primary-key fetch.
3. Precomputing derived views via a job queue is the standard answer when one entity belongs to many views.
4. **More workers can make a locked system slower.** The bottleneck was contention, not throughput. This is the counterintuitive lesson worth remembering.
5. Partitioning the queue by a natural key (subreddit) partitions the lock domain along with it. Fix contention by narrowing what contends, not by adding parallelism.
