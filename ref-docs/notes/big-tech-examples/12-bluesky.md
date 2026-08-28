# 12. How Bluesky Works

**Source:** [How Bluesky Works](https://newsletter.systemdesign.one/p/how-does-bluesky-work) - Neo Kim, #65, Jan 2025
**Coverage:** Free preview, but unusually complete - all six feature sections are readable. Only "Bluesky Quality Attributes" at the end is gated.

## Why decentralized

Twitter's centralized moderation had three problems as it grew: a single authority increases the risk of error, introduces bias, and becomes a bottleneck. Bluesky started as a research initiative for a decentralized social network.

**Three decentralized architectures:**
- **Federated** - client-server, but different people run different parts and the parts talk to each other
- **Peer-to-peer** - no client/server distinction, every device is both
- **Blockchain** - distributed ledger for consensus and trustless interaction

Bluesky chose **federated** for the familiar client-server model, reliability, and convenience. Servers communicate over HTTP. Analogy: email - a Gmail user can message a Protonmail user.

The framework is **ATProto** (Authenticated Transfer Protocol); Bluesky is one app built on it. User data is shared across ATProto apps, so switching from Bluesky to a photo-sharing or blogging app on ATProto **keeps your social graph**.

## 1. Posts and the data model

**Repository** = the collection of data published by a single user (post text, timestamps).
- Data layer is **SQLite**, one database per repository.
- Records are **CBOR**-encoded (compact binary) before storage, for low cost.

**Data server** hosts many repositories.
- Exposes HTTP; acts as the proxy for all client interaction.
- Handles authentication and authorization.
- Includes tooling to auto-apply federation updates.
- **6 million user repositories on a single data server at $150/month.**

Analogy: the repository is a Git repo and the data server is GitHub. Moving a repo between data servers is like moving a repo from GitHub to GitLab.

**The critical modeling decision:** a user's repository does **not** store actions their followers took (likes, comments on their posts). Those live only in the **actor's** repository. So the like count on your post is scattered across every liker's repository.

Pushing updates to each follower's repository would be expensive. Instead:

**Crawler** subscribes to every data server for updates (new posts, likes, comments). Data servers notify it in real time over **WebSockets**. The crawler combines all users' actions into a single stream over one TCP connection. It **forwards, it does not index**.

**Index server** consumes the stream and aggregates it into consumable form - the derived-data layer.
- Written in **Go** for concurrency
- **ScyllaDB** (NoSQL) for horizontal scalability
- **Redis** cache, because it is the most read-heavy service
- **JWT** for inter-service auth

**Displaying a post:**
1. Request routes via the user's data server to the index server
2. Data server finds who the user follows by reading their repository
3. Index server builds a list of post IDs in reverse-chronological order
4. Index server expands IDs into full posts
5. Responds to the client

**In short: the user repository stores primary data; the index server stores derived data.**

**Media**: stored on the data server's disk, referenced in the repository by a cryptographic ID (**CID**). The index server fetches from the data server on request and caches on the **CDN**.

## 2. Profiles and identity

Following someone only updates **your** repository, adding a reference to their **DID** (decentralized identifier). Follower counts are computed by indexing every repository - the article compares this to how Google finds inbound links by crawling the whole web.

**DID vs handle:** the DID is immutable, the handle is mutable. Posts are stored by DID and the handle is displayed alongside, so **changing your handle does not break your old posts**. Every account gets a `bsky.social` subdomain handle by default.

**Custom domain verification via DNS:**
1. User enters their custom domain in settings
2. Bluesky generates a unique text value (a public key)
3. User stores it in the domain's **DNS TXT record**
4. The index server periodically checks the TXT record and validates the handle

## 3. Timeline and custom feeds

**Timeline** = your own posts in reverse-chronological order. But your repository has no like/comment counts, so the request goes to the index server for aggregated data. Popular users' timelines are cached.

**Feed** = posts from people you follow. Bluesky supports **custom feeds** with arbitrary logic - **50,000+ exist**. A custom feed is a filter over keywords or users.

Feed generation:
1. Crawler generates the stream from data servers
2. **Feed generator** (a separate service) consumes the stream
3. It filters, sorts, and ranks by custom logic
4. It produces a list of post IDs
5. The index server populates content on request

**Cursor-based pagination** for fetching. A sequential unique column (post timestamp) is the cursor; requests carry it as the offset; responses return the next cursor. The **client** decides window size based on its viewport. Prevents a full table scan on the index server.

## 4. Content moderation

A **label** is metadata categorizing content. Users choose to hide or warn on posts with a given label; the preference lives on their data server.

1. Moderation service consumes the crawler's stream
2. It analyzes content and assigns labels
3. Index server stores content plus label
4. User requests route via the data server to the index server
5. **The data server injects label IDs into HTTP request headers** before forwarding
6. Index server applies the label settings in its response

Data server operators also do basic moderation, filtering muted users before responding.

The design goal: a user can post anything, but the content is moderated before it is shown publicly - and the moderation policy is a per-user, per-server choice rather than one global authority.

## 5. Social proof, and Roaring Bitmaps

"How many people I follow also follow Jay?"

**Naive:** query who I follow, then parallel-query each of their follow lists, then check for Jay. Parallel query count grows with your follow count. Does not scale.

**Better:** treat it as a **set intersection**. Set 1 = people I follow. Set 2 = people who follow Jay. Intersect.

**MVP with an in-memory graph service:**
- Each user has a 32-character DID, converted to **uint64** to cut memory
- Each DID keeps two sets: follows and followers
- Redis Sets were rejected because they do not use multiple CPU cores at once

Still too much memory and too slow to start. So they moved to **Roaring Bitmaps**.

The progression is worth understanding:

**Bitmap** - binary states as a bit array. Set the index of everyone you follow to 1. Constant-time lookup for "do I follow X". Fast bitwise ops. But **inefficient for sparse data**: with 100 users you need a 100-bit array even if you follow one person.

**Run-length encoding** - compress runs of consecutive 0s and 1s into counts. Following the last 10 of 100 users stores as "90 zeros, 10 ones". Great compression, but useless for randomly distributed data, and a lookup must walk the whole bitset.

**Roaring Bitmaps** - compressed bitmaps, ~100x faster. Data is split into **containers, each using a different storage mechanism based on its density**:
- Dense data -> fixed-size bit array
- Large contiguous integer ranges -> run-length encoding
- Sparse data -> sorted array of integers

Set intersection runs in parallel, converting containers to a common format as needed. Graph data is stored and sent over the network in Roaring Bitmap's own serialization format. Many graph service instances run for HA and rolling updates.

## 6. Short video (up to 90s)

Streamed over **HLS**.

1. Video encoded at several quality levels (480p, 720p, 1080p...)
2. Each encoding split into **5-second segments**
3. Client checks network conditions and requests the appropriate quality

**Two playlist types:**
- **Master playlist** - all available quality levels
- **Media playlist** - all segments for one quality level

Client downloads the master, picks a media playlist based on network conditions, then downloads segments in order.

Videos and playlists are cached in the CDN; stream requests are routed there via **302 redirects**.

**Analytics tricks:**
- View count = requests to the **master playlist** file
- The master playlist response carries a **session ID**, included in subsequent media playlist requests to track the session
- Seconds watched = the last fetched segment

Subtitles are text with their own media playlist, referenced from the master playlist.

## Behind the paywall

"Bluesky Quality Attributes" - presumably the availability, scalability, and consistency analysis.

## Takeaways

1. The core federated trade-off: **writes are cheap and local (only your repository changes), reads are expensive and global (aggregate across everyone)**. The index server exists entirely to absorb that cost.
2. Separating primary data (repositories, source of truth, user-owned, portable) from derived data (index server, rebuildable) is what makes account portability possible.
3. Immutable ID + mutable handle is the right identity model any time a user-facing name can change.
4. Roaring Bitmaps are the answer when you need fast set intersections over large, unevenly-dense integer sets. Worth knowing by name.
5. DNS TXT records are a free, decentralized domain-ownership proof.
6. The HLS analytics tricks (view count from master playlist hits, watch time from last segment) are elegant - measurement falls out of the protocol rather than needing separate instrumentation.
