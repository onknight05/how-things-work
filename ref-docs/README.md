# How Things Work

A local archive of [The System Design Newsletter](https://newsletter.systemdesign.one/) by Neo Kim, plus study notes on 19 of its case studies.

- **192 articles** archived as PDF, 2023-05-01 to 2026-07-29
- **19 study notes** written from the big-tech case studies
- **116 free / 76 paid** - paid posts are archived as their public preview

## Layout

```
README.md                        this index - everything is here
System Design Playbook.pdf       Neo Kim's free 19-topic playbook
export-sources.sh                re-export the 19 big-tech PDFs
export-archive.sh                re-export the full archive
notes/
  big-tech-examples/             19 study notes
sources/
  big-tech-examples/             the 19 source PDFs
  archive/
    manifest.tsv                 index -> slug -> url
    pdf/                         192 PDFs, NNN-slug.pdf
```

**On the Summary column:** for the 19 posts with study notes it is my own one-line summary, written from reading the article. For every other row it is the post's own subtitle, with the issue number and reading-time note stripped. I have not read all 192, so the rest are the publisher's words rather than my assessment.

## Study notes

Written from the 19 big-tech case studies.

| # | System | Title | Summary | Note | PDF |
|---|---|---|---|---|---|
| 01 | WhatsApp | [System Design Interview: Design WhatsApp](https://newsletter.systemdesign.one/p/whatsapp-system-design) | Real-time messaging, WebSockets, offline delivery | [note](notes/big-tech-examples/01-whatsapp.md) | [PDF](sources/big-tech-examples/01-whatsapp.pdf) |
| 02 | YouTube | [System Design Interview: Design YouTube](https://newsletter.systemdesign.one/p/youtube-system-design) | Video upload, transcoding, adaptive streaming | [note](notes/big-tech-examples/02-youtube.md) | [PDF](sources/big-tech-examples/02-youtube.pdf) |
| 03 | Instagram | [How Instagram Scaled to 2.5 Billion Users](https://newsletter.systemdesign.one/p/instagram-infrastructure) | Geo-partitioned Cassandra, Akkio, Python at scale | [note](notes/big-tech-examples/03-instagram.md) | [PDF](sources/big-tech-examples/03-instagram.pdf) |
| 04 | Stripe payments | [Designing a Payment Backend with Stripe Integration](https://newsletter.systemdesign.one/p/design-a-payment-system) | Card lifecycle, idempotency, webhooks, ledgers | [note](notes/big-tech-examples/04-stripe-payments.md) | [PDF](sources/big-tech-examples/04-stripe-payments.pdf) |
| 05 | Google Docs | [How Does Google Docs Work 🔥](https://newsletter.systemdesign.one/p/how-does-google-docs-work) | Operational Transformation, latency hiding | [note](notes/big-tech-examples/05-google-docs.md) | [PDF](sources/big-tech-examples/05-google-docs.pdf) |
| 06 | Cloudflare Postgres | [How Cloudflare Was Able to Support 55 Million Requests per Second With Only 15 Postgres Clusters](https://newsletter.systemdesign.one/p/postgresql-scalability) | Multi-tenant Postgres, PgBouncer, TCP Vegas | [note](notes/big-tech-examples/06-cloudflare-postgres.md) | [PDF](sources/big-tech-examples/06-cloudflare-postgres.pdf) |
| 07 | Meta serverless | [How Meta Serverless Handles 11.5 Million Function Calls per Second](https://newsletter.systemdesign.one/p/serverless-architecture) | XFaaS, universal worker model, backpressure | [note](notes/big-tech-examples/07-meta-serverless.md) | [PDF](sources/big-tech-examples/07-meta-serverless.pdf) |
| 08 | Airbnb | [System Design Interview: Design Airbnb](https://newsletter.systemdesign.one/p/airbnb-system-design) | Double-booking, ACID vs saga, read/write skew | [note](notes/big-tech-examples/08-airbnb.md) | [PDF](sources/big-tech-examples/08-airbnb.pdf) |
| 09 | Spotify | [System Design Interview Question: Design Spotify](https://newsletter.systemdesign.one/p/spotify-system-design) | Audio streaming, signed URLs, HLS/DASH | [note](notes/big-tech-examples/09-spotify.md) | [PDF](sources/big-tech-examples/09-spotify.pdf) |
| 10 | Slack | [Slack Architecture](https://systemdesign.one/slack-architecture/) | Atomic broadcast, snapshot service, logical clocks | [note](notes/big-tech-examples/10-slack.md) | [PDF](sources/big-tech-examples/10-slack.pdf) |
| 11 | Reddit | [How Reddit Works 🔥](https://newsletter.systemdesign.one/p/reddit-architecture) | Ranked lists, job queues, lock contention | [note](notes/big-tech-examples/11-reddit.md) | [PDF](sources/big-tech-examples/11-reddit.pdf) |
| 12 | Bluesky | [How Bluesky Works 🦋](https://newsletter.systemdesign.one/p/how-does-bluesky-work) | Federation, ATProto, Roaring Bitmaps | [note](notes/big-tech-examples/12-bluesky.md) | [PDF](sources/big-tech-examples/12-bluesky.pdf) |
| 13 | Tinder | [How Tinder Scaled to 1.6 Billion Swipes per Day](https://newsletter.systemdesign.one/p/tinder-architecture) | S2 geosharding, Kafka ordering, hot shards | [note](notes/big-tech-examples/13-tinder.md) | [PDF](sources/big-tech-examples/13-tinder.pdf) |
| 14 | Twitter timeline | [System Design Interview: Design Twitter/X Timeline - A Frontend Deep Dive](https://newsletter.systemdesign.one/p/system-design-interview-twitter) | Frontend system design, RADIO, normalization | [note](notes/big-tech-examples/14-twitter-timeline.md) | [PDF](sources/big-tech-examples/14-twitter-timeline.pdf) |
| 15 | Uber nearby drivers | [How Uber Finds Nearby Drivers at 1 Million Requests per Second](https://newsletter.systemdesign.one/p/how-does-uber-find-nearby-drivers) | H3 hexagonal index, map matching | [note](notes/big-tech-examples/15-uber-nearby-drivers.md) | [PDF](sources/big-tech-examples/15-uber-nearby-drivers.pdf) |
| 16 | AWS Lambda | [How Amazon Lambda Works 🔥](https://newsletter.systemdesign.one/p/how-does-aws-lambda-work) | microVMs, Firecracker, snapshot cold starts | [note](notes/big-tech-examples/16-aws-lambda.md) | [PDF](sources/big-tech-examples/16-aws-lambda.pdf) |
| 17 | Zoom | [5 Reasons Why Zoom Was Able to Support 300 Million Video Calls a Day](https://newsletter.systemdesign.one/p/zoom-architecture) | SVC layered video, client-side everything | [note](notes/big-tech-examples/17-zoom.md) | [PDF](sources/big-tech-examples/17-zoom.pdf) |
| 18 | AirTags | [How Do AirTags Work](https://newsletter.systemdesign.one/p/how-do-airtags-work) | BLE crowd-sourced location, asymmetric crypto | [note](notes/big-tech-examples/18-airtags.md) | [PDF](sources/big-tech-examples/18-airtags.pdf) |
| 19 | ChatGPT / LLMs | [Everything You Need to Know to Understand How LLMs Like ChatGPT Actually Work](https://newsletter.systemdesign.one/p/llm-concepts) | 33 LLM concepts, no maths | [note](notes/big-tech-examples/19-chatgpt-llms.md) | [PDF](sources/big-tech-examples/19-chatgpt-llms.pdf) |

**On coverage:** 14 of the 19 are paywalled after a free preview. Those notes cover the preview faithfully and end with a "Behind the paywall" section naming what is gated. Notes 15 and 18 additionally fill gaps from the free *System Design Playbook* PDF ([System Design Playbook.pdf](System%20Design%20Playbook.pdf)), cited inline where used. The Slack row links the fuller [systemdesign.one](https://systemdesign.one/slack-architecture/) blog version, which is what the PDF and note are based on; a shorter newsletter post of the same name also exists.

## Cross-cutting themes

These recur across the collection and are worth learning once.

**Get the payload off the app servers.** Pre-signed upload URLs and CDN-served manifests
appear in YouTube (02), Spotify (09), WhatsApp media (01), and Twitter media upload (14).
The application tier should only ever move JSON.

**Cursor pagination, never offset.** Named explicitly in YouTube (02), Slack (10),
Bluesky (12), and Twitter (14). Offset forces the database to read and discard skipped
rows, and the window shifts under concurrent writes.

**Space-filling-curve geo-indexes.** Tinder uses Google's S2 (13), Uber built H3 (15).
Both map 2D coordinates to a hierarchical 64-bit cell ID used simultaneously as proximity
index and shard key. Hexagons (H3) give uniform neighbor distance; squares (S2) are simpler.

**Job queues for expensive writes.** Reddit's post submission and voting (11), WhatsApp's
message persistence (01), Slack's search indexing (10). The user-facing write becomes an
enqueue.

**Contention is not throughput.** Reddit (11) is the best example: adding vote processors
made the system *slower* because they fought over the same lock. Partitioning the queue by
subreddit fixed it with the same worker count.

**Congestion control transfers.** Cloudflare applies TCP Vegas to database connections (06);
Meta uses TCP-congestion-style backpressure for FaaS callers (07). Any shared resource with
a measurable RTT can use these algorithms.

**Idempotency keys generated by the client.** WhatsApp `client_message_id` (01), Airbnb
frontend-generated `reservationId` (08), Stripe idempotency headers (04). The server cannot
distinguish a retry from an intentional duplicate, so the client must say.

**Cold start: make it fast or make it rare.** AWS Lambda snapshots a running microVM (16);
Meta pools workers by language so a warm one almost always exists (07). The isolation
requirement decides which strategy is available to you.

**Primary data vs derived data.** Bluesky's repositories vs index server (12), Reddit's
posts vs precomputed lists (11), Slack's chat DB vs snapshot service (10). Keep the source
of truth small and rebuildable views separate.

## Full archive

All 192 posts, oldest to newest.

### Two numbering schemes

**`#`** is chronological position, 001 to 192, and matches the PDF filename.

**`Issue`** is the newsletter's own number, from each post's `#N:` subtitle. 164 posts carry one and they reach **#165** - the range shown on the archive page. The two counts differ for three reasons:

- **28 pages were never assigned an issue number** - early 2023 posts published before numbering began, the nine "Master the Art of System Design Interviews" weekly roundups, and announcement or resource pages. Marked `-`.
- **#43 is used twice** (How Lyft Supports Rides to 21 Million Users, and How Dropbox Scaled to 100 Thousand Users).
- **#112 and #133 were skipped** by the publisher. No posts are missing at those numbers.

So 164 numbered posts span a range reaching #165, and 192 pages exist in total.

### Counts by year

| Year | Posts | Free | Paid | Issue range |
|---|---|---|---|---|
| 2023 | 49 | 49 | 0 | #1-#30 |
| 2024 | 34 | 24 | 10 | #31-#63 |
| 2025 | 54 | 32 | 22 | #64-#110 |
| 2026 | 55 | 11 | 44 | #111-#165 |
| **All** | **192** | **116** | **76** | **#1-#165** |

### 2023

| # | Issue | Date | Title | Summary | PDF | Notes |
|---|---|---|---|---|---|---|
| 001 | - | 2023-05-01 | [Distributed Counter](https://newsletter.systemdesign.one/p/distributed-counter) | Sharded Counter | [PDF](sources/archive/pdf/001-distributed-counter.pdf) |  |
| 002 | - | 2023-05-07 | [Back of the Envelope](https://newsletter.systemdesign.one/p/back-of-the-envelope) | Capacity Planning System Design | [PDF](sources/archive/pdf/002-back-of-the-envelope.pdf) |  |
| 003 | - | 2023-05-28 | [Slack Architecture](https://newsletter.systemdesign.one/p/slack-architecture) | Atomic broadcast, snapshot service, logical clocks | [PDF](sources/archive/pdf/003-slack-architecture.pdf) | [10-slack](notes/big-tech-examples/10-slack.md) |
| 004 | - | 2023-05-31 | [Leaderboard System Design](https://newsletter.systemdesign.one/p/leaderboard-system-design) | Real-Time Gaming Leaderboard | [PDF](sources/archive/pdf/004-leaderboard-system-design.pdf) |  |
| 005 | - | 2023-05-31 | [Live Comment System Design](https://newsletter.systemdesign.one/p/live-comment-system-design) | Real-Time Live Commenting Platform | [PDF](sources/archive/pdf/005-live-comment-system-design.pdf) |  |
| 006 | - | 2023-05-31 | [Real Time Presence Platform System Design](https://newsletter.systemdesign.one/p/real-time-presence-platform-system) | User Online Status Indicator | [PDF](sources/archive/pdf/006-real-time-presence-platform-system.pdf) |  |
| 007 | - | 2023-06-25 | [Launching a Weekly Newsletter for System Design](https://newsletter.systemdesign.one/p/1-launching-a-weekly-newsletter-for) | Weekly 1: System Design Interview Weekly Newsletter | [PDF](sources/archive/pdf/007-1-launching-a-weekly-newsletter-for.pdf) |  |
| 008 | - | 2023-06-30 | [What Is Service Discovery?](https://newsletter.systemdesign.one/p/what-is-service-discovery) | Service Discovery In Microservices | [PDF](sources/archive/pdf/008-what-is-service-discovery.pdf) |  |
| 009 | - | 2023-07-02 | [Master the Art of System Design Interviews](https://newsletter.systemdesign.one/p/2-weekly-system-design-newsletter) | Weekly 2: System Design Interview Weekly Newsletter | [PDF](sources/archive/pdf/009-2-weekly-system-design-newsletter.pdf) |  |
| 010 | - | 2023-07-06 | [Master the Art of System Design Interviews](https://newsletter.systemdesign.one/p/3-weekly-system-design-newsletter) | Weekly 3: System Design Interview Weekly Newsletter | [PDF](sources/archive/pdf/010-3-weekly-system-design-newsletter.pdf) |  |
| 011 | - | 2023-07-10 | [What Is Gossip Protocol?](https://newsletter.systemdesign.one/p/what-is-gossip-protocol) | Broadcast Algorithm in Distributed Systems | [PDF](sources/archive/pdf/011-what-is-gossip-protocol.pdf) |  |
| 012 | - | 2023-07-15 | [Master the Art of System Design Interviews](https://newsletter.systemdesign.one/p/4-master-the-art-of-system-design) | Weekly 4: System Design Interview Weekly Newsletter | [PDF](sources/archive/pdf/012-4-master-the-art-of-system-design.pdf) |  |
| 013 | - | 2023-07-23 | [Master the Art of System Design Interviews](https://newsletter.systemdesign.one/p/5-master-the-art-of-system-design) | Weekly 5: System Design Interview Weekly Newsletter | [PDF](sources/archive/pdf/013-5-master-the-art-of-system-design.pdf) |  |
| 014 | - | 2023-07-25 | [Consistency Patterns](https://newsletter.systemdesign.one/p/feed-consistency-patterns) | Consistency Models in Distributed Systems | [PDF](sources/archive/pdf/014-feed-consistency-patterns.pdf) |  |
| 015 | - | 2023-07-30 | [Master the Art of System Design Interviews](https://newsletter.systemdesign.one/p/6-master-the-art-of-system-design) | Weekly 6: System Design Interview Weekly Newsletter | [PDF](sources/archive/pdf/015-6-master-the-art-of-system-design.pdf) |  |
| 016 | - | 2023-08-06 | [Master the Art of System Design Interviews](https://newsletter.systemdesign.one/p/weekly-7-master-the-art-of-system) | Weekly 7: System Design Interview Weekly Newsletter | [PDF](sources/archive/pdf/016-weekly-7-master-the-art-of-system.pdf) |  |
| 017 | - | 2023-08-12 | [Hinted Handoff Demystified](https://newsletter.systemdesign.one/p/hinted-handoff-demystified) | High Availability Architecture in Distributed Systems | [PDF](sources/archive/pdf/017-hinted-handoff-demystified.pdf) |  |
| 018 | - | 2023-08-15 | [Master the Art of System Design Interviews](https://newsletter.systemdesign.one/p/weekly-system-design-newsletter) | Weekly 8: System Design Interview Weekly Newsletter | [PDF](sources/archive/pdf/018-weekly-system-design-newsletter.pdf) |  |
| 019 | - | 2023-08-20 | [Big Announcement: System Design Case Studies](https://newsletter.systemdesign.one/p/system-design-newsletter) | Starting Next Week - Every Sunday Delivered To Your Inbox | [PDF](sources/archive/pdf/019-system-design-newsletter.pdf) |  |
| 020 | #1 | 2023-08-27 | [8 Reasons Why WhatsApp Was Able to Support 50 Billion Messages a Day With Only 32 Engineers](https://newsletter.systemdesign.one/p/whatsapp-engineering) | Learn More - Awesome WhatsApp Engineering | [PDF](sources/archive/pdf/020-whatsapp-engineering.pdf) |  |
| 021 | #2 | 2023-09-03 | [This Is How Quora Shards MySQL to Handle 13+ Terabytes](https://newsletter.systemdesign.one/p/mysql-sharding) | Must-Know Tips - Best Sharding Techniques for MySQL | [PDF](sources/archive/pdf/021-mysql-sharding.pdf) |  |
| 022 | #3 | 2023-09-10 | [Tumblr Shares Database Migration Strategy With 60+ Billion Rows](https://newsletter.systemdesign.one/p/how-to-migrate-a-mysql-database) | Read Now - Amazing Database Migration Technique | [PDF](sources/archive/pdf/022-how-to-migrate-a-mysql-database.pdf) |  |
| 023 | #4 | 2023-09-14 | [Amazon Prime Video Microservices Top Failure](https://newsletter.systemdesign.one/p/prime-video-microservices) | Read Now - Awful Microservices Architecture | [PDF](sources/archive/pdf/023-prime-video-microservices.pdf) |  |
| 024 | #5 | 2023-09-16 | [11 Reasons Why YouTube Was Able to Support 100 Million Video Views a Day With Only 9 Engineers](https://newsletter.systemdesign.one/p/youtube-scalability) | Read Now - YouTube Top 11 Scalability Techniques | [PDF](sources/archive/pdf/024-youtube-scalability.pdf) |  |
| 025 | #6 | 2023-09-17 | [How Disney+ Hotstar Scaled to 25 Million Concurrent Users](https://newsletter.systemdesign.one/p/hotstar-scaling) | You Need to Read This - Amazing Scalability Patterns | [PDF](sources/archive/pdf/025-hotstar-scaling.pdf) |  |
| 026 | #7 | 2023-09-21 | [This Is How Airbnb Adopted HTTP Streaming to Save 84 Million USD in Costs](https://newsletter.systemdesign.one/p/what-is-critical-rendering-path) | Read Now - Awesome Web Optimisation Technique | [PDF](sources/archive/pdf/026-what-is-critical-rendering-path.pdf) |  |
| 027 | #8 | 2023-09-24 | [Tech Stack Evolution at Levels.fyi](https://newsletter.systemdesign.one/p/levels-fyi-google-sheets) | Read Now - No Backend to Serving 2.5 Million Unique Users a Month | [PDF](sources/archive/pdf/027-levels-fyi-google-sheets.pdf) |  |
| 028 | #9 | 2023-09-28 | [This Is How Stripe Does Rate Limiting to Build Scalable APIs](https://newsletter.systemdesign.one/p/rate-limiter) | Read Now - Awesome Rate Limiter | [PDF](sources/archive/pdf/028-rate-limiter.pdf) |  |
| 029 | #10 | 2023-10-01 | [6 Proven Guidelines on Open Sourcing From Tumblr](https://newsletter.systemdesign.one/p/open-source-guidelines) | Check This Out - Incredible Open Sourcing Techniques | [PDF](sources/archive/pdf/029-open-source-guidelines.pdf) |  |
| 030 | #11 | 2023-10-05 | [Top 5 Caching Patterns](https://newsletter.systemdesign.one/p/caching-patterns) | Read Now - How to Update the Cache | [PDF](sources/archive/pdf/030-caching-patterns.pdf) |  |
| 031 | #12 | 2023-10-08 | [How LinkedIn Adopted Protocol Buffers to Reduce Latency by 60%](https://newsletter.systemdesign.one/p/protocol-buffers-vs-json) | You Need to Read This - Awful JSON Serialization | [PDF](sources/archive/pdf/031-protocol-buffers-vs-json.pdf) |  |
| 032 | #13 | 2023-10-10 | [7 Simple Ways to Fail System Design Interview](https://newsletter.systemdesign.one/p/design-system-newsletter) | ⚠️ Warning - Don’t Try This in a Real Interview | [PDF](sources/archive/pdf/032-design-system-newsletter.pdf) |  |
| 033 | #14 | 2023-10-12 | [How Giphy Delivers 10 Billion GIFs a Day to 1 Billion Users](https://newsletter.systemdesign.one/p/cdn-explained) | And CDN Explained Like You’re Five | [PDF](sources/archive/pdf/033-cdn-explained.pdf) |  |
| 034 | #15 | 2023-10-17 | [How LinkedIn Scaled to 930 Million Users](https://newsletter.systemdesign.one/p/scalable-software-architecture) | Software Architecture Evolution at LinkedIn | [PDF](sources/archive/pdf/034-scalable-software-architecture.pdf) |  |
| 035 | #16 | 2023-10-19 | [How Shopify Handles Flash Sales at 32 Million Requests per Minute](https://newsletter.systemdesign.one/p/shopify-flash-sale) | Learn More - Awesome Shopify Engineering | [PDF](sources/archive/pdf/035-shopify-flash-sale.pdf) |  |
| 036 | #17 | 2023-10-24 | [Wechat Architecture That Powers 1.67 Billion Monthly Users](https://newsletter.systemdesign.one/p/chat-application-architecture) | Read Now - Architecture Overview Chat Application | [PDF](sources/archive/pdf/036-chat-application-architecture.pdf) |  |
| 037 | #18 | 2023-10-26 | [Slack Architecture That Powers Billions of Messages a Day](https://newsletter.systemdesign.one/p/messaging-architecture) | Read Now - Awesome Slack Architecture | [PDF](sources/archive/pdf/037-messaging-architecture.pdf) |  |
| 038 | #19 | 2023-10-31 | [Microservices Lessons From Netflix](https://newsletter.systemdesign.one/p/netflix-microservices) | Check This Out - Awesome Microservices Guide | [PDF](sources/archive/pdf/038-netflix-microservices.pdf) |  |
| 039 | #20 | 2023-11-08 | [How Discord Boosts Performance With Code-Splitting](https://newsletter.systemdesign.one/p/what-is-code-splitting-in-react) | Read Now - Fantastic Frontend Engineering | [PDF](sources/archive/pdf/039-what-is-code-splitting-in-react.pdf) |  |
| 040 | #21 | 2023-11-14 | [Everything You Need to Know About Micro Frontends](https://newsletter.systemdesign.one/p/micro-frontends) | Read Now - How 0.1% Companies Scale Development Teams | [PDF](sources/archive/pdf/040-micro-frontends.pdf) |  |
| 041 | #22 | 2023-11-16 | [How Does Netflix Work?](https://newsletter.systemdesign.one/p/how-does-netflix-work) | Learn More - What Happens When You Press Play? | [PDF](sources/archive/pdf/041-how-does-netflix-work.pdf) |  |
| 042 | #23 | 2023-11-21 | [Everything You Need to Know About Consistent Hashing](https://newsletter.systemdesign.one/p/what-is-consistent-hashing) | Read Now - Algorithm to Build a Planet-Scale Distributed Cache | [PDF](sources/archive/pdf/042-what-is-consistent-hashing.pdf) |  |
| 043 | #24 | 2023-11-26 | [What Happens When You Type google.com in the Browser?](https://newsletter.systemdesign.one/p/what-happens-when-you-type-google-com-in-browser) | Learn More - What Happens When You Type a URL Into Your Browser? | [PDF](sources/archive/pdf/043-what-happens-when-you-type-google-com-in-browser.pdf) |  |
| 044 | #25 | 2023-11-28 | [Everything You Need to Know About Gossip Protocol](https://newsletter.systemdesign.one/p/gossiping-protocol) | Learn More - How Distributed Systems Gossip | [PDF](sources/archive/pdf/044-gossiping-protocol.pdf) |  |
| 045 | #26 | 2023-12-03 | [How Uber Computes ETA at Half a Million Requests per Second](https://newsletter.systemdesign.one/p/uber-eta) | And How Online Maps Work Explained Like You’re Twelve | [PDF](sources/archive/pdf/045-uber-eta.pdf) |  |
| 046 | #27 | 2023-12-06 | [How to Scale an App to 10 Million Users on AWS](https://newsletter.systemdesign.one/p/aws-scale) | And High Scalability Explained Like You're Twelve | [PDF](sources/archive/pdf/046-aws-scale.pdf) |  |
| 047 | #28 | 2023-12-11 | [5 Reasons Why Zoom Was Able to Support 300 Million Video Calls a Day](https://newsletter.systemdesign.one/p/zoom-architecture) | SVC layered video, client-side everything | [PDF](sources/archive/pdf/047-zoom-architecture.pdf) | [17-zoom](notes/big-tech-examples/17-zoom.md) |
| 048 | #29 | 2023-12-19 | [Virtual Waiting Room Architecture That Handles High-Demand Ticket Sales at SeatGeek](https://newsletter.systemdesign.one/p/virtual-waiting-room) | How Virtual Waiting Room Handles Ticket Sales | [PDF](sources/archive/pdf/048-virtual-waiting-room.pdf) |  |
| 049 | #30 | 2023-12-26 | [How PayPal Was Able to Support a Billion Transactions per Day With Only 8 Virtual Machines](https://newsletter.systemdesign.one/p/actor-model) | Learn More - Awesome PayPal Engineering | [PDF](sources/archive/pdf/049-actor-model.pdf) |  |

### 2024

| # | Issue | Date | Title | Summary | PDF | Notes |
|---|---|---|---|---|---|---|
| 050 | #31 | 2024-01-04 | [How Uber Finds Nearby Drivers at 1 Million Requests per Second](https://newsletter.systemdesign.one/p/how-does-uber-find-nearby-drivers) | H3 hexagonal index, map matching | [PDF](sources/archive/pdf/050-how-does-uber-find-nearby-drivers.pdf) | [15-uber-nearby-drivers](notes/big-tech-examples/15-uber-nearby-drivers.md) |
| 051 | #32 | 2024-01-12 | [How Cloudflare Was Able to Support 55 Million Requests per Second With Only 15 Postgres Clusters](https://newsletter.systemdesign.one/p/postgresql-scalability) | Multi-tenant Postgres, PgBouncer, TCP Vegas | [PDF](sources/archive/pdf/051-postgresql-scalability.pdf) | [06-cloudflare-postgres](notes/big-tech-examples/06-cloudflare-postgres.md) |
| 052 | #33 | 2024-01-21 | [How Hashnode Generates Feed at Scale](https://newsletter.systemdesign.one/p/feed-architecture) | Learn More - Awesome Personalized Feed Architecture | [PDF](sources/archive/pdf/052-feed-architecture.pdf) |  |
| 053 | #34 | 2024-01-28 | [How 0.1% Companies Do Hyperscaling](https://newsletter.systemdesign.one/p/cell-based-architecture) | And Cell Based Architecture Explained Like You’re Twenty | [PDF](sources/archive/pdf/053-cell-based-architecture.pdf) |  |
| 054 | #35 | 2024-02-10 | [How Disney+ Hotstar Delivered 5 Billion Emojis in Real Time](https://newsletter.systemdesign.one/p/hotstar-architecture) | Learn More - Hotstar Architecture for Emojis | [PDF](sources/archive/pdf/054-hotstar-architecture.pdf) |  |
| 055 | #36 | 2024-02-18 | [How Canva Supports Real-Time Collaboration for 135 Million Monthly Users](https://newsletter.systemdesign.one/p/rsocket) | Learn More - Awesome RSocket | [PDF](sources/archive/pdf/055-rsocket.pdf) |  |
| 056 | #37 | 2024-02-25 | [How Zapier Automates Billions of Tasks](https://newsletter.systemdesign.one/p/zapier-architecture) | Learn More - Zapier Architecture Overview | [PDF](sources/archive/pdf/056-zapier-architecture.pdf) |  |
| 057 | #38 | 2024-03-05 | [How Amazon S3 Achieves 99.999999999% Durability](https://newsletter.systemdesign.one/p/amazon-s3-durability) | Break Into Incredible Amazon Engineering | [PDF](sources/archive/pdf/057-amazon-s3-durability.pdf) |  |
| 058 | #39 | 2024-03-12 | [How Khan Academy Scaled to 30 Million Users](https://newsletter.systemdesign.one/p/khan-academy-architecture) | Break Into Khan Academy Architecture | [PDF](sources/archive/pdf/058-khan-academy-architecture.pdf) |  |
| 059 | #40 | 2024-03-19 | [How Tinder Scaled to 1.6 Billion Swipes per Day](https://newsletter.systemdesign.one/p/tinder-architecture) | S2 geosharding, Kafka ordering, hot shards | [PDF](sources/archive/pdf/059-tinder-architecture.pdf) | [13-tinder](notes/big-tech-examples/13-tinder.md) |
| 060 | #41 | 2024-03-26 | [How Amazon Scaled E-commerce Shopping Cart Data Infrastructure](https://newsletter.systemdesign.one/p/amazon-dynamo-architecture) | Break Into Amazon Dynamo White Paper | [PDF](sources/archive/pdf/060-amazon-dynamo-architecture.pdf) |  |
| 061 | #42 | 2024-04-02 | [How Disney+ Scaled to 11 Million Users on Launch Day](https://newsletter.systemdesign.one/p/disney-architecture) | A Simple Introduction to Disney+ Architecture | [PDF](sources/archive/pdf/061-disney-architecture.pdf) |  |
| 062 | #43 | 2024-04-12 | [How Lyft Support Rides to 21 Million Users](https://newsletter.systemdesign.one/p/lyft-engineering) | Break Into Lyft Architecture | [PDF](sources/archive/pdf/062-lyft-engineering.pdf) |  |
| 063 | #43 | 2024-04-23 | [How Dropbox Scaled to 100 Thousand Users in a Year After Launch](https://newsletter.systemdesign.one/p/dropbox-architecture) | Break Into Early Architecture of Dropbox | [PDF](sources/archive/pdf/063-dropbox-architecture.pdf) |  |
| 064 | #44 | 2024-05-03 | [How McDonald’s Food Delivery Platform Handles 20,000 Orders per Second](https://newsletter.systemdesign.one/p/mcdonalds-architecture) | Break Into McDonald’s Architecture | [PDF](sources/archive/pdf/064-mcdonalds-architecture.pdf) |  |
| 065 | #45 | 2024-05-09 | [How Stripe Prevents Double Payment Using Idempotent API](https://newsletter.systemdesign.one/p/idempotent-api) | A Simple Introduction to Idempotent API | [PDF](sources/archive/pdf/065-idempotent-api.pdf) |  |
| 066 | #46 | 2024-05-17 | [How Razorpay Scaled to Handle Flash Sales at 1500 Requests per Second](https://newsletter.systemdesign.one/p/payment-gateway-architecture) | A Case Study on Payment Gateway Scalability (5 min read) | [PDF](sources/archive/pdf/066-payment-gateway-architecture.pdf) |  |
| 067 | #47 | 2024-05-24 | [How Facebook Scaled Live Video to a Billion Users](https://newsletter.systemdesign.one/p/live-streaming-architecture) | Break Into Live Streaming Architecture | [PDF](sources/archive/pdf/067-live-streaming-architecture.pdf) |  |
| 068 | #48 | 2024-05-31 | [How YouTube Was Able to Support 2.49 Billion Users With MySQL](https://newsletter.systemdesign.one/p/vitess-mysql) | Break Into Vitess Architecture | [PDF](sources/archive/pdf/068-vitess-mysql.pdf) |  |
| 069 | #49 | 2024-06-11 | [How Instagram Scaled to 2.5 Billion Users](https://newsletter.systemdesign.one/p/instagram-infrastructure) | Geo-partitioned Cassandra, Akkio, Python at scale | [PDF](sources/archive/pdf/069-instagram-infrastructure.pdf) | [03-instagram](notes/big-tech-examples/03-instagram.md) |
| 070 | #50 | 2024-06-20 | [Why Is Redis a Distributed Swiss Army Knife 💭](https://newsletter.systemdesign.one/p/redis-use-cases) | Break Into Redis Use Cases | [PDF](sources/archive/pdf/070-redis-use-cases.pdf) |  |
| 071 | #51 | 2024-07-04 | [How Halo Scaled to 11.6 Million Users Using the Saga Design Pattern 🎮](https://newsletter.systemdesign.one/p/saga-design-pattern) | Break Into Saga Design Pattern | [PDF](sources/archive/pdf/071-saga-design-pattern.pdf) |  |
| 072 | #52 | 2024-07-18 | [How Meta Achieves 99.99999999% Cache Consistency 🎯](https://newsletter.systemdesign.one/p/cache-consistency) | Break Into Meta Engineering | [PDF](sources/archive/pdf/072-cache-consistency.pdf) |  |
| 073 | #53 | 2024-08-05 | [How Netflix Uses Chaos Engineering to Create Resilience Systems 🐒](https://newsletter.systemdesign.one/p/chaos-engineering) | Break Into Netflix Engineering | [PDF](sources/archive/pdf/073-chaos-engineering.pdf) |  |
| 074 | #54 | 2024-08-20 | [How to Scale an App to 100 Million Users on GCP 🚀](https://newsletter.systemdesign.one/p/google-cloud-scalability) | A Simple Guide to Scalability | [PDF](sources/archive/pdf/074-google-cloud-scalability.pdf) |  |
| 075 | #55 | 2024-09-03 | [How Amazon Lambda Works 🔥](https://newsletter.systemdesign.one/p/how-does-aws-lambda-work) | microVMs, Firecracker, snapshot cold starts | [PDF](sources/archive/pdf/075-how-does-aws-lambda-work.pdf) | [16-aws-lambda](notes/big-tech-examples/16-aws-lambda.md) |
| 076 | #56 | 2024-09-15 | [Amazon Frugal Architecture Explained 💰](https://newsletter.systemdesign.one/p/frugal-architecture) | And How to Properly Scale Your Business | [PDF](sources/archive/pdf/076-frugal-architecture.pdf) |  |
| 077 | #57 | 2024-09-30 | [How Google Search Works 🔥](https://newsletter.systemdesign.one/p/search-engine-architecture) | Break Into Google Search Engine Architecture | [PDF](sources/archive/pdf/077-search-engine-architecture.pdf) |  |
| 078 | #58 | 2024-10-11 | [How Facebook Was Able to Support a Billion Users via Software Load Balancer ⚡](https://newsletter.systemdesign.one/p/facebook-load-balancer) | Break into Meta Engineering | [PDF](sources/archive/pdf/078-facebook-load-balancer.pdf) |  |
| 079 | #59 | 2024-10-25 | [How Amazon S3 Works ✨](https://newsletter.systemdesign.one/p/s3-architecture) | Break Into Amazon Engineering | [PDF](sources/archive/pdf/079-s3-architecture.pdf) |  |
| 080 | #60 | 2024-11-09 | [How Google Ads Was Able to Support 4.77 Billion Users With a SQL Database 🔥](https://newsletter.systemdesign.one/p/cloud-spanner-database) | Break Into Google Spanner Architecture | [PDF](sources/archive/pdf/080-cloud-spanner-database.pdf) |  |
| 081 | #61 | 2024-11-18 | [How Databases Keep Passwords Securely 🔒](https://newsletter.systemdesign.one/p/how-to-store-passwords-in-database) | Break Into Security Fundamentals | [PDF](sources/archive/pdf/081-how-to-store-passwords-in-database.pdf) |  |
| 082 | #62 | 2024-12-04 | [How Nginx Was Able to Support 1 Million Concurrent Connections on a Single Server ✨](https://newsletter.systemdesign.one/p/how-does-nginx-work) | Break Into Nginx Architecture | [PDF](sources/archive/pdf/082-how-does-nginx-work.pdf) |  |
| 083 | #63 | 2024-12-22 | [How Shopify Handled 30TB per Minute With a Modular Monolith Architecture 🔥](https://newsletter.systemdesign.one/p/modular-monolith) | Break Into Modular Monolith Architecture | [PDF](sources/archive/pdf/083-modular-monolith.pdf) |  |

### 2025

| # | Issue | Date | Title | Summary | PDF | Notes |
|---|---|---|---|---|---|---|
| 084 | #64 | 2025-01-08 | [How Do AirTags Work](https://newsletter.systemdesign.one/p/how-do-airtags-work) | BLE crowd-sourced location, asymmetric crypto | [PDF](sources/archive/pdf/084-how-do-airtags-work.pdf) | [18-airtags](notes/big-tech-examples/18-airtags.md) |
| 085 | - | 2025-01-13 | [Get Better With System Design in 2025 🔥](https://newsletter.systemdesign.one/p/system-design-in-2025) | Take Survey and Get Rewards | [PDF](sources/archive/pdf/085-system-design-in-2025.pdf) |  |
| 086 | #65 | 2025-01-22 | [How Bluesky Works 🦋](https://newsletter.systemdesign.one/p/how-does-bluesky-work) | Federation, ATProto, Roaring Bitmaps | [PDF](sources/archive/pdf/086-how-does-bluesky-work.pdf) | [12-bluesky](notes/big-tech-examples/12-bluesky.md) |
| 087 | #66 | 2025-02-04 | [1 Simple Technique to Scale Microservices Architecture 🚀](https://newsletter.systemdesign.one/p/how-to-scale-microservices) | How Great Software Engineers Build Microservices | [PDF](sources/archive/pdf/087-how-to-scale-microservices.pdf) |  |
| 088 | - | 2025-02-07 | [Your YouTube Channel to Learn System Design 🔥](https://newsletter.systemdesign.one/p/system-design-youtube-channel) | System Design YouTube Channel | [PDF](sources/archive/pdf/088-system-design-youtube-channel.pdf) |  |
| 089 | #67 | 2025-02-28 | [How Do Websockets Work ✨](https://newsletter.systemdesign.one/p/how-do-websockets-work) | A Simple Introduction to Websockets | [PDF](sources/archive/pdf/089-how-do-websockets-work.pdf) |  |
| 090 | #68 | 2025-03-27 | [How Apple Pay Handles 41 Million Transactions a Day Securely 💸](https://newsletter.systemdesign.one/p/how-does-apple-pay-work) | Break Into Apple Pay Architecture | [PDF](sources/archive/pdf/090-how-does-apple-pay-work.pdf) |  |
| 091 | #69 | 2025-04-16 | [How Figma Scaled to 4M Users—Without Fancy Databases 🔥](https://newsletter.systemdesign.one/p/postgres-scale) | Break Into Postgres Scalability | [PDF](sources/archive/pdf/091-postgres-scale.pdf) |  |
| 092 | #70 | 2025-05-02 | [How DNS Works 🔥](https://newsletter.systemdesign.one/p/what-is-a-dns-server-and-how-does-it-work) | Distributed Hierarchical Database for 5.35B Users | [PDF](sources/archive/pdf/092-what-is-a-dns-server-and-how-does-it-work.pdf) |  |
| 093 | #71 | 2025-05-10 | [How JWT Works ✨](https://newsletter.systemdesign.one/p/how-jwt-works) | Break Into JSON Web Token | [PDF](sources/archive/pdf/093-how-jwt-works.pdf) |  |
| 094 | #72 | 2025-05-19 | [How Load Balancing Algorithms Really Work ⭐](https://newsletter.systemdesign.one/p/load-balancing-algorithms) | Break Into Load Balancing Algorithms | [PDF](sources/archive/pdf/094-load-balancing-algorithms.pdf) |  |
| 095 | - | 2025-05-23 | [System Design Playbook 🔥](https://newsletter.systemdesign.one/p/system-design-pdf) | Download My Playbook for Free | [PDF](sources/archive/pdf/095-system-design-pdf.pdf) |  |
| 096 | #73 | 2025-05-29 | [How API Gateway Actually Work ⭐](https://newsletter.systemdesign.one/p/how-api-gateway-works) | Break Into API Gateway | [PDF](sources/archive/pdf/096-how-api-gateway-works.pdf) |  |
| 097 | #74 | 2025-06-13 | [Everything You Need to Know About Cache Strategies ⭐](https://newsletter.systemdesign.one/p/cache-strategies) | A Simple Introduction to Cache Strategies | [PDF](sources/archive/pdf/097-cache-strategies.pdf) |  |
| 098 | #75 | 2025-06-18 | [Concurrency Is Not Parallelism 🔥](https://newsletter.systemdesign.one/p/concurrency-is-not-parallelism) | Break Into Concurrency vs Parallelism | [PDF](sources/archive/pdf/098-concurrency-is-not-parallelism.pdf) |  |
| 099 | #76 | 2025-07-03 | [How Reddit Works 🔥](https://newsletter.systemdesign.one/p/reddit-architecture) | Ranked lists, job queues, lock contention | [PDF](sources/archive/pdf/099-reddit-architecture.pdf) | [11-reddit](notes/big-tech-examples/11-reddit.md) |
| 100 | #77 | 2025-07-11 | [Forward Proxy vs Reverse Proxy ✨](https://newsletter.systemdesign.one/p/forward-proxy-vs-reverse-proxy) | Break Into Proxy Servers | [PDF](sources/archive/pdf/100-forward-proxy-vs-reverse-proxy.pdf) |  |
| 101 | - | 2025-07-25 | [Expense Templates](https://newsletter.systemdesign.one/p/expense-templates) | - | [PDF](sources/archive/pdf/101-expense-templates.pdf) |  |
| 102 | #78 | 2025-07-25 | [How to Scale Code Reviews 🔥](https://newsletter.systemdesign.one/p/how-to-do-code-review) | How Great Software Engineers Do Code Reviews | [PDF](sources/archive/pdf/102-how-to-do-code-review.pdf) |  |
| 103 | #79 | 2025-07-29 | [How Amazon S3 Achieves Strong Consistency Without Sacrificing 99.99% Availability 🌟](https://newsletter.systemdesign.one/p/s3-strong-consistency) | Break Into Amazon S3 Architecture | [PDF](sources/archive/pdf/103-s3-strong-consistency.pdf) |  |
| 104 | #80 | 2025-08-05 | [How to Improve Availability Using Deployment Patterns ★](https://newsletter.systemdesign.one/p/deployment-patterns) | Break Into Deployment Patterns | [PDF](sources/archive/pdf/104-deployment-patterns.pdf) |  |
| 105 | #81 | 2025-08-07 | [How Does HTTPS Work 🔥](https://newsletter.systemdesign.one/p/how-does-https-work) | Fundamental Communication Protocol of the Web | [PDF](sources/archive/pdf/105-how-does-https-work.pdf) |  |
| 106 | #82 | 2025-08-14 | [How Do Webhooks Work ⭐](https://newsletter.systemdesign.one/p/how-do-webhooks-work) | Break Into Webhooks Pattern | [PDF](sources/archive/pdf/106-how-do-webhooks-work.pdf) |  |
| 107 | #83 | 2025-08-19 | [HTTP Headers to Build 10X APIs 🔥](https://newsletter.systemdesign.one/p/http-headers) | Break Into HTTP Headers | [PDF](sources/archive/pdf/107-http-headers.pdf) |  |
| 108 | #84 | 2025-08-22 | [How Does Google Docs Work 🔥](https://newsletter.systemdesign.one/p/how-does-google-docs-work) | Operational Transformation, latency hiding | [PDF](sources/archive/pdf/108-how-does-google-docs-work.pdf) | [05-google-docs](notes/big-tech-examples/05-google-docs.md) |
| 109 | #85 | 2025-08-29 | [API Gateway vs Load Balancer vs Reverse Proxy 🌟](https://newsletter.systemdesign.one/p/api-gateway-load-balancer-reverse-proxy) | Break Into Edge Architecture | [PDF](sources/archive/pdf/109-api-gateway-load-balancer-reverse-proxy.pdf) |  |
| 110 | #86 | 2025-09-07 | [7 Best Practices for API Design 🔥](https://newsletter.systemdesign.one/p/best-practices-for-api-design) | Break into API design | [PDF](sources/archive/pdf/110-best-practices-for-api-design.pdf) |  |
| 111 | #87 | 2025-09-12 | [9 Best Practices for API Security ⚔️](https://newsletter.systemdesign.one/p/api-security-best-practices) | Break Into API Security | [PDF](sources/archive/pdf/111-api-security-best-practices.pdf) |  |
| 112 | #88 | 2025-09-16 | [11 System Design Concepts Explained, Simply](https://newsletter.systemdesign.one/p/11-system-design-concepts-explained) | Break Into System Design | [PDF](sources/archive/pdf/112-11-system-design-concepts-explained.pdf) |  |
| 113 | #89 | 2025-09-18 | [How Sidecar Pattern Works ✨](https://newsletter.systemdesign.one/p/sidecar-pattern) | Break Into Design Patterns | [PDF](sources/archive/pdf/113-sidecar-pattern.pdf) |  |
| 114 | #90 | 2025-09-19 | [5 Rate Limiting Strategies Explained, Simply 🚦](https://newsletter.systemdesign.one/p/rate-limiting) | Break Into Rate Limiting | [PDF](sources/archive/pdf/114-rate-limiting.pdf) |  |
| 115 | #91 | 2025-09-25 | [How Kafka Works](https://newsletter.systemdesign.one/p/how-kafka-works) | Learn Everything About Apache Kafka’s Architecture, Including Brokers, KRaft, Topic Partition... | [PDF](sources/archive/pdf/115-how-kafka-works.pdf) |  |
| 116 | #92 | 2025-09-30 | [API Versioning - A Deep Dive](https://newsletter.systemdesign.one/p/api-versioning) | Understanding API Versioning Strategies | [PDF](sources/archive/pdf/116-api-versioning.pdf) |  |
| 117 | #93 | 2025-10-06 | [System Design Interview Question: Design Spotify](https://newsletter.systemdesign.one/p/spotify-system-design) | Audio streaming, signed URLs, HLS/DASH | [PDF](sources/archive/pdf/117-spotify-system-design.pdf) | [09-spotify](notes/big-tech-examples/09-spotify.md) |
| 118 | #94 | 2025-10-15 | [How Meta Serverless Handles 11.5 Million Function Calls per Second](https://newsletter.systemdesign.one/p/serverless-architecture) | XFaaS, universal worker model, backpressure | [PDF](sources/archive/pdf/118-serverless-architecture.pdf) | [07-meta-serverless](notes/big-tech-examples/07-meta-serverless.md) |
| 119 | #95 | 2025-10-24 | [Stacked Diffs - Simply Explained](https://newsletter.systemdesign.one/p/stacked-diffs) | A Code Review Workflow That Will Make You a 10X Software Engineer | [PDF](sources/archive/pdf/119-stacked-diffs.pdf) |  |
| 120 | #96 | 2025-10-29 | [How RPC Actually Works](https://newsletter.systemdesign.one/p/how-rpc-works) | What Is RPC? Understanding Remote Procedure Calls for Microservices. | [PDF](sources/archive/pdf/120-how-rpc-works.pdf) |  |
| 121 | - | 2025-11-01 | [Tools](https://newsletter.systemdesign.one/p/tools) | - | [PDF](sources/archive/pdf/121-tools.pdf) |  |
| 122 | #97 | 2025-11-03 | [Everything You Need to Know to Understand How LLMs Like ChatGPT Actually Work](https://newsletter.systemdesign.one/p/llm-concepts) | 33 LLM concepts, no maths | [PDF](sources/archive/pdf/122-llm-concepts.pdf) | [19-chatgpt-llms](notes/big-tech-examples/19-chatgpt-llms.md) |
| 123 | #98 | 2025-11-06 | [21 Git Commands for Software Engineers](https://newsletter.systemdesign.one/p/commands-in-git) | Git bisect, Git blame, Git stash and 18 others. | [PDF](sources/archive/pdf/123-commands-in-git.pdf) |  |
| 124 | #99 | 2025-11-11 | [21 Frontend System Design Concepts for Software Engineers](https://newsletter.systemdesign.one/p/frontend-system-design) | A practical guide to building fast, scalable, and reliable web apps | [PDF](sources/archive/pdf/124-frontend-system-design.pdf) |  |
| 125 | - | 2025-11-11 | [System Design Vault](https://newsletter.systemdesign.one/p/system-design-247) | - | [PDF](sources/archive/pdf/125-system-design-247.pdf) |  |
| 126 | #100 | 2025-11-15 | [I Studied How Top 0.1% Engineering Teams Do Code Reviews](https://newsletter.systemdesign.one/p/code-review-best-practices) | Here Is What I Learned… | [PDF](sources/archive/pdf/126-code-review-best-practices.pdf) |  |
| 127 | #101 | 2025-11-18 | [How Stock Exchange Works](https://newsletter.systemdesign.one/p/stock-exchange-system-design) | Stock Exchange System Design - Part 1 | [PDF](sources/archive/pdf/127-stock-exchange-system-design.pdf) |  |
| 128 | #102 | 2025-11-23 | [A Systematic Breakdown of 15 Cloud Architecture Pitfalls](https://newsletter.systemdesign.one/p/cloud-system-design) | An Analytical Look at Common Design Mistakes on the Cloud | [PDF](sources/archive/pdf/128-cloud-system-design.pdf) |  |
| 129 | #103 | 2025-11-25 | [System Design Interview: Design Twitter/X Timeline - A Frontend Deep Dive](https://newsletter.systemdesign.one/p/system-design-interview-twitter) | Frontend system design, RADIO, normalization | [PDF](sources/archive/pdf/129-system-design-interview-twitter.pdf) | [14-twitter-timeline](notes/big-tech-examples/14-twitter-timeline.md) |
| 130 | #104 | 2025-11-29 | [How Stock Exchange Processes 6 Million Events per Second with Microsecond Latency](https://newsletter.systemdesign.one/p/disruptor-pattern) | Stock Exchange System Design - Part 2 | [PDF](sources/archive/pdf/130-disruptor-pattern.pdf) |  |
| 131 | #105 | 2025-12-04 | [Distributed Systems – A Deep Dive](https://newsletter.systemdesign.one/p/distributed-systems) | Understanding Distributed Systems | [PDF](sources/archive/pdf/131-distributed-systems.pdf) |  |
| 132 | #106 | 2025-12-08 | [System Design Interview: Design WhatsApp](https://newsletter.systemdesign.one/p/whatsapp-system-design) | Real-time messaging, WebSockets, offline delivery | [PDF](sources/archive/pdf/132-whatsapp-system-design.pdf) | [01-whatsapp](notes/big-tech-examples/01-whatsapp.md) |
| 133 | #107 | 2025-12-11 | [Design Stock Exchange - A Deep Dive](https://newsletter.systemdesign.one/p/system-design-stock-exchange) | System Design Stock Exchange - Part 3 | [PDF](sources/archive/pdf/133-system-design-stock-exchange.pdf) |  |
| 134 | #108 | 2025-12-16 | [System Design Question: Design WhatsApp](https://newsletter.systemdesign.one/p/design-a-chat-system) | System Design Interview - Part 2 | [PDF](sources/archive/pdf/134-design-a-chat-system.pdf) |  |
| 135 | #109 | 2025-12-19 | [Context Engineering 101: How ChatGPT Stays on Track](https://newsletter.systemdesign.one/p/what-is-context-engineering) | What is Context Engineering | [PDF](sources/archive/pdf/135-what-is-context-engineering.pdf) |  |
| 136 | #110 | 2025-12-26 | [MCP - A Deep Dive](https://newsletter.systemdesign.one/p/how-mcp-works) | Understanding Model Context Protocol | [PDF](sources/archive/pdf/136-how-mcp-works.pdf) |  |
| 137 | - | 2025-12-30 | [System Design Roadmap](https://newsletter.systemdesign.one/p/system-design-roadmap) | - | [PDF](sources/archive/pdf/137-system-design-roadmap.pdf) |  |

### 2026

| # | Issue | Date | Title | Summary | PDF | Notes |
|---|---|---|---|---|---|---|
| 138 | #111 | 2026-01-05 | [What Makes an AI Agent Different From ChatGPT?](https://newsletter.systemdesign.one/p/ai-agents-explained) | AI Agents Explained: How They Go From Instructions to Action | [PDF](sources/archive/pdf/138-ai-agents-explained.pdf) |  |
| 139 | - | 2026-01-12 | [21 Cybersecurity Terms Every Software Engineer Must Know](https://newsletter.systemdesign.one/p/cybersecurity-fundamentals) | A practical glossary to help you speak the language of modern security teams | [PDF](sources/archive/pdf/139-cybersecurity-fundamentals.pdf) |  |
| 140 | #113 | 2026-01-15 | [System Design Interview: Design Airbnb](https://newsletter.systemdesign.one/p/airbnb-system-design) | Double-booking, ACID vs saga, read/write skew | [PDF](sources/archive/pdf/140-airbnb-system-design.pdf) | [08-airbnb](notes/big-tech-examples/08-airbnb.md) |
| 141 | #114 | 2026-01-20 | [How Uber Payment System Handles 30 Million Transactions Per Day](https://newsletter.systemdesign.one/p/payment-system-design) | Payment System Design - Part 1 | [PDF](sources/archive/pdf/141-payment-system-design.pdf) |  |
| 142 | #115 | 2026-01-24 | [The Entire Computer Science Stack, Explained In 51 Images](https://newsletter.systemdesign.one/p/computer-science-101) | Fifty-one visuals that show how everything connects in computer science from the ground up | [PDF](sources/archive/pdf/142-computer-science-101.pdf) |  |
| 143 | #116 | 2026-01-28 | [How ChatGPT's New Marketplace Actually Works](https://newsletter.systemdesign.one/p/apps-in-chatgpt) | Apps in ChatGPT (Turning Conversations Into Interactive Workflows) | [PDF](sources/archive/pdf/143-apps-in-chatgpt.pdf) |  |
| 144 | #117 | 2026-01-29 | [System Design Interview: Design YouTube](https://newsletter.systemdesign.one/p/youtube-system-design) | Video upload, transcoding, adaptive streaming | [PDF](sources/archive/pdf/144-youtube-system-design.pdf) | [02-youtube](notes/big-tech-examples/02-youtube.md) |
| 145 | #118 | 2026-01-31 | [What a Supermarket Checkout Line Can Teach You About Message Queues](https://newsletter.systemdesign.one/p/what-is-a-message-queue) | What Is a Message Queue? | [PDF](sources/archive/pdf/145-what-is-a-message-queue.pdf) |  |
| 146 | #119 | 2026-02-02 | [I struggled to code with AI until I learned this workflow](https://newsletter.systemdesign.one/p/ai-coding-workflow) | AI coding workflow | [PDF](sources/archive/pdf/146-ai-coding-workflow.pdf) |  |
| 147 | - | 2026-02-07 | [Cracking the Code Review (15 Mega Prompts)](https://newsletter.systemdesign.one/p/cracking-the-code-review) | - | [PDF](sources/archive/pdf/147-cracking-the-code-review.pdf) |  |
| 148 | #120 | 2026-02-07 | [I struggled with system design until I learned these 114 concepts](https://newsletter.systemdesign.one/p/system-design-concepts) | Part 1 - scalability, availability, reliability, and 35 others. | [PDF](sources/archive/pdf/148-system-design-concepts.pdf) |  |
| 149 | #121 | 2026-02-12 | [Behavioral Interview Playbook for Software Engineers](https://newsletter.systemdesign.one/p/common-behavioral-interview-questions) | Proven strategies to ace behavioral interviews | [PDF](sources/archive/pdf/149-common-behavioral-interview-questions.pdf) |  |
| 150 | #122 | 2026-02-14 | [I struggled with system design until I learned these 114 concepts](https://newsletter.systemdesign.one/p/system-design-core-concepts) | Part 2 - websockets, gateway, distributed cache, and 35 others. | [PDF](sources/archive/pdf/150-system-design-core-concepts.pdf) |  |
| 151 | #123 | 2026-02-19 | [Timsort Algorithm - A Deep Dive](https://newsletter.systemdesign.one/p/timsort-algorithm) | The Fastest Real-World Sorting Algorithm | [PDF](sources/archive/pdf/151-timsort-algorithm.pdf) |  |
| 152 | #124 | 2026-02-21 | [System Design Interview: Design Web Crawler and Search Engine](https://newsletter.systemdesign.one/p/web-crawler-system-design) | System Design Interview | [PDF](sources/archive/pdf/152-web-crawler-system-design.pdf) |  |
| 153 | #125 | 2026-02-25 | [System Design Interview: Design ChatGPT](https://newsletter.systemdesign.one/p/chatgpt-system-design) | System Design Interview | [PDF](sources/archive/pdf/153-chatgpt-system-design.pdf) |  |
| 154 | #126 | 2026-02-28 | [A Crash Course on High Availability](https://newsletter.systemdesign.one/p/what-is-high-availability) | What Is High Availability | [PDF](sources/archive/pdf/154-what-is-high-availability.pdf) |  |
| 155 | #127 | 2026-03-03 | [Context Engineering vs Prompt Engineering](https://newsletter.systemdesign.one/p/context-engineering-vs-prompt-engineering) | A Developer’s Guide to Writing Better Prompts and Building Better Context | [PDF](sources/archive/pdf/155-context-engineering-vs-prompt-engineering.pdf) |  |
| 156 | #128 | 2026-03-07 | [I Struggled With System Design Interview Until I Learned This Framework](https://newsletter.systemdesign.one/p/how-to-prepare-for-system-design-interview) | How I Failed My Amazon System Design Interview (And What I Learned) | [PDF](sources/archive/pdf/156-how-to-prepare-for-system-design-interview.pdf) |  |
| 157 | #129 | 2026-03-10 | [I struggled with system design until I learned these 114 concepts](https://newsletter.systemdesign.one/p/system-design-fundamentals) | Part 3 - Webhooks, WebRTC, CQRS, and 35 others. | [PDF](sources/archive/pdf/157-system-design-fundamentals.pdf) |  |
| 158 | #130 | 2026-03-14 | [21 Reinforcement Learning (RL) Concepts Explained Simply](https://newsletter.systemdesign.one/p/what-is-reinforcement-learning) | Finally understand RL without getting confused by its fancy math equations | [PDF](sources/archive/pdf/158-what-is-reinforcement-learning.pdf) |  |
| 159 | #131 | 2026-03-18 | [I struggled with AI agents until I built an incident response agent](https://newsletter.systemdesign.one/p/how-do-ai-agents-work) | Step-by-step guide to building your first AI agent | [PDF](sources/archive/pdf/159-how-do-ai-agents-work.pdf) |  |
| 160 | #132 | 2026-03-23 | [RAG - A Deep Dive](https://newsletter.systemdesign.one/p/how-rag-works) | Understanding Retrieval-Augmented Generation | [PDF](sources/archive/pdf/160-how-rag-works.pdf) |  |
| 161 | #134 | 2026-03-24 | [The Mobile Engineer's Guide to System Design Interviews](https://newsletter.systemdesign.one/p/mobile-system-design-interview) | Mobile System Design Interview | [PDF](sources/archive/pdf/161-mobile-system-design-interview.pdf) |  |
| 162 | #135 | 2026-03-25 | [The 53 Concepts for Highly Effective Mobile System Design](https://newsletter.systemdesign.one/p/mobile-system-design) | Part 1 - Client-Server Architecture, Push Notifications, Offline-First, and 16 others. | [PDF](sources/archive/pdf/162-mobile-system-design.pdf) |  |
| 163 | #136 | 2026-04-01 | [Amazon S3 - A Deep Dive](https://newsletter.systemdesign.one/p/aws-s3-system-design) | How S3 Actually Works | [PDF](sources/archive/pdf/163-aws-s3-system-design.pdf) |  |
| 164 | #137 | 2026-04-07 | [Everything You Need to Know to Design GenAI Systems From Scratch](https://newsletter.systemdesign.one/p/generative-ai-system-design) | Part 1 - Generative AI Masterclass | [PDF](sources/archive/pdf/164-generative-ai-system-design.pdf) |  |
| 165 | #138 | 2026-04-09 | [11 AI Concepts Explained, Simply](https://newsletter.systemdesign.one/p/ai-concepts) | Break into AI Engineering | [PDF](sources/archive/pdf/165-ai-concepts.pdf) |  |
| 166 | #139 | 2026-04-15 | [I rejected 1000s of resumes at Meta](https://newsletter.systemdesign.one/p/software-engineer-resume) | This is what they got wrong | [PDF](sources/archive/pdf/166-software-engineer-resume.pdf) |  |
| 167 | #140 | 2026-04-22 | [9 Agentic Patterns, Simply Explained](https://newsletter.systemdesign.one/p/agentic-design-patterns) | The design decisions behind modern AI systems—how each design pattern works, where it breaks... | [PDF](sources/archive/pdf/167-agentic-design-patterns.pdf) |  |
| 168 | #141 | 2026-04-25 | [Vector Database - A Deep Dive](https://newsletter.systemdesign.one/p/what-is-a-vector-database) | A Beginner’s Guide to the AI Stack’s Most Misunderstood Component | [PDF](sources/archive/pdf/168-what-is-a-vector-database.pdf) |  |
| 169 | #142 | 2026-04-27 | [29 LLM Evaluation Concepts Every Engineer Needs to Know](https://newsletter.systemdesign.one/p/llm-evals) | From “it looked fine in testing” to a system you can actually trust | [PDF](sources/archive/pdf/169-llm-evals.pdf) |  |
| 170 | #143 | 2026-04-30 | [Multi-Agent Architectures, Clearly Explained](https://newsletter.systemdesign.one/p/multi-agent-system) | Coordination architectures, protocols connecting them, and how to pick the right one before y... | [PDF](sources/archive/pdf/170-multi-agent-system.pdf) |  |
| 171 | #144 | 2026-05-04 | [Design a personal AI chat assistant](https://newsletter.systemdesign.one/p/ai-chat-assistant) | Part 2 - Generative AI Masterclass | [PDF](sources/archive/pdf/171-ai-chat-assistant.pdf) |  |
| 172 | #145 | 2026-05-07 | [I struggled with mobile system design until I learned these 53 concepts](https://newsletter.systemdesign.one/p/mobile-system-design-concepts) | Part 2 - Conflict resolution, certificate pinning, rendering performance, and 17 others. | [PDF](sources/archive/pdf/172-mobile-system-design-concepts.pdf) |  |
| 173 | #146 | 2026-05-12 | [How ML Systems Actually Work: From Data to Deployment](https://newsletter.systemdesign.one/p/machine-learning-system-design-interview) | From Embeddings to Feature Stores - 38 Concepts That Power Netflix, Uber, and Spotify | [PDF](sources/archive/pdf/173-machine-learning-system-design-interview.pdf) |  |
| 174 | #147 | 2026-05-17 | [AI Agents: State, Memory, Consistency - A Deep Dive](https://newsletter.systemdesign.one/p/ai-agent-memory) | Understanding State, Memory, and Consistency in AI Agents | [PDF](sources/archive/pdf/174-ai-agent-memory.pdf) |  |
| 175 | #148 | 2026-05-25 | [How Virtual Machines Work - A Deep Dive](https://newsletter.systemdesign.one/p/virtualization-architecture) | Part 1 - DevOps Mastermind | [PDF](sources/archive/pdf/175-virtualization-architecture.pdf) |  |
| 176 | #149 | 2026-05-28 | [How to get ahead of 99% of software engineers with AI agents](https://newsletter.systemdesign.one/p/agentic-ai-use-cases) | Change your software workflow with AI agents | [PDF](sources/archive/pdf/176-agentic-ai-use-cases.pdf) |  |
| 177 | #150 | 2026-06-04 | [Design Knowledge Q&A System](https://newsletter.systemdesign.one/p/ai-based-knowledge-management-system) | Part 3 - Generative AI Masterclass | [PDF](sources/archive/pdf/177-ai-based-knowledge-management-system.pdf) |  |
| 178 | #151 | 2026-06-08 | [The Anatomy of OpenClaw](https://newsletter.systemdesign.one/p/openclaw-architecture) | Understanding How OpenClaw Works | [PDF](sources/archive/pdf/178-openclaw-architecture.pdf) |  |
| 179 | #152 | 2026-06-10 | [Designing a Payment Backend with Stripe Integration](https://newsletter.systemdesign.one/p/design-a-payment-system) | Card lifecycle, idempotency, webhooks, ledgers | [PDF](sources/archive/pdf/179-design-a-payment-system.pdf) | [04-stripe-payments](notes/big-tech-examples/04-stripe-payments.md) |
| 180 | #153 | 2026-06-14 | [How Docker Works - A Deep Dive](https://newsletter.systemdesign.one/p/how-do-docker-containers-work) | Part 2 - DevOps Mastermind | [PDF](sources/archive/pdf/180-how-do-docker-containers-work.pdf) |  |
| 181 | #154 | 2026-06-17 | [30 Core Agentic Engineering Concepts, Explained Simply](https://newsletter.systemdesign.one/p/agentic-engineering) | What an agent is, how to configure one, when to use multiple, and how to keep them from doing... | [PDF](sources/archive/pdf/181-agentic-engineering.pdf) |  |
| 182 | #155 | 2026-06-19 | [The Secret Architecture Behind AI Data Centers](https://newsletter.systemdesign.one/p/what-is-ai-infrastructure) | Why AI breakthroughs are really infrastructure breakthroughs | [PDF](sources/archive/pdf/182-what-is-ai-infrastructure.pdf) |  |
| 183 | #156 | 2026-06-22 | [mobile system design was HARD until I learned these 53 concepts](https://newsletter.systemdesign.one/p/system-design-mobile) | Part 3 - Modular Architecture, Feature Flags, Staged Rollouts, and 11 others. | [PDF](sources/archive/pdf/183-system-design-mobile.pdf) |  |
| 184 | #157 | 2026-06-24 | [You Won’t Use Claude The Same Way After Understanding This Folder](https://newsletter.systemdesign.one/p/claude-folder) | A map of every file inside, and why it controls what Claude does before you type a word | [PDF](sources/archive/pdf/184-claude-folder.pdf) |  |
| 185 | #158 | 2026-06-26 | [A2A Protocol - Deep Dive](https://newsletter.systemdesign.one/p/agent-to-agent-protocol) | How AI agents collaborate to solve complex tasks | [PDF](sources/archive/pdf/185-agent-to-agent-protocol.pdf) |  |
| 186 | #159 | 2026-07-02 | [Content Delivery Network (CDN) - A Deep Dive](https://newsletter.systemdesign.one/p/how-does-cdn-work) | A clear introduction to CDNs and their core concepts | [PDF](sources/archive/pdf/186-how-does-cdn-work.pdf) |  |
| 187 | #160 | 2026-07-07 | [How to use AI agents better than 99% of people](https://newsletter.systemdesign.one/p/graph-based-agent-memory) | A full guide to graph shaped memory for AI agents | [PDF](sources/archive/pdf/187-graph-based-agent-memory.pdf) |  |
| 188 | #161 | 2026-07-13 | [Kubernetes - A Deep Dive](https://newsletter.systemdesign.one/p/kubernetes-architecture) | Part 3 - DevOps Mastermind | [PDF](sources/archive/pdf/188-kubernetes-architecture.pdf) |  |
| 189 | #162 | 2026-07-17 | [How to Build a Domain Expert AI](https://newsletter.systemdesign.one/p/fine-tuning-ai-models) | Part 4 - Generative AI Masterclass | [PDF](sources/archive/pdf/189-fine-tuning-ai-models.pdf) |  |
| 190 | #163 | 2026-07-20 | [What Happens When Your Coding Agent Actually Knows Your Architecture?](https://newsletter.systemdesign.one/p/how-to-use-notebooklm) | How I turned NotebookLM into a grounded knowledge layer for PR reviews, design reviews, debug... | [PDF](sources/archive/pdf/190-how-to-use-notebooklm.pdf) |  |
| 191 | #164 | 2026-07-23 | [I struggled with "microservices" until I learned these 22 patterns](https://newsletter.systemdesign.one/p/microservices-design-patterns) | A field guide to splitting systems, keeping data correct, and surviving failure in production | [PDF](sources/archive/pdf/191-microservices-design-patterns.pdf) |  |
| 192 | #165 | 2026-07-29 | [What You Need to Master (And Avoid) to Build Fast, Reliable, and Scalable APIs](https://newsletter.systemdesign.one/p/api-performance) | Nine Tips for High-Performance APIs | [PDF](sources/archive/pdf/192-api-performance.pdf) |  |

## Regenerating

```sh
./export-sources.sh          # the 19 big-tech PDFs
./export-archive.sh          # all 192 archive PDFs (4 workers)
./export-archive.sh 6        # with 6 parallel Chrome workers
```

Both scripts render with headless Chrome so pages keep their real CSS and diagrams, and both skip files that already exist - delete a PDF to re-fetch it. A watchdog kills Chrome once the output stops growing, because Substack pages keep background network activity alive and Chrome will otherwise write the PDF and never exit.

## Attribution

All source material is by **Neo Kim** and guest authors (Hayk Simonyan, Yangshun Tay, Louis-François Bouchard). The Slack article is licensed **CC BY-NC-ND 4.0** and requires attribution with a backlink. The *System Design Playbook* PDF is for educational use only, not to be sold, repackaged, or copied.

This is a personal archive of a working writer's paid newsletter. The notes are study summaries in my own words and the indexes hold titles, dates, and links only. If you get value from it, [subscribe](https://newsletter.systemdesign.one/).
