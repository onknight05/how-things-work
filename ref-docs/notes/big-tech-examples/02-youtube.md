# 02. How YouTube Works

**Source:** [System Design Interview: Design YouTube](https://newsletter.systemdesign.one/p/youtube-system-design) - Neo Kim, #117, Jan 2026
**Coverage:** Free preview only. Cuts off right after API design, before the transcoding pipeline deep dive.

## The problem

A video platform is not a file-sharing service. Every upload becomes 6+ resolutions x hundreds of segments, and every view is a latency-sensitive stream that must adapt to whatever network the viewer is on.

Core challenges named:
- Exabyte-scale storage, millions of concurrent viewers
- Global low latency
- Adaptive bitrate delivery
- Heavy async processing per upload
- Read-heavy (100 views per 1 upload) so caching dominates

Same patterns apply to Netflix, Twitch, TikTok.

## Clarifying questions (and why each one matters)

This article is structured as an interview dialogue. The framing is worth stealing:

| Question | Answer | Why it changes the design |
|---|---|---|
| What scale? | 1M uploads/day, 100M DAU | Drives sharding, partitioning, caching |
| Read:write ratio? | ~100:1 | Read-heavy, so optimize streaming |
| Max file size? | 256 GB | Forces multipart upload + chunking |
| Formats/resolutions? | MP4/AVI/MOV, 240p-4K | Needs a multi-rendition transcoding pipeline |
| Streaming latency target? | First frame < 500ms | Requires CDN + ABR |
| Upload processing time? | 10-30 min | Processing can be fully async |
| Eventual consistency OK for new uploads? | Yes | Availability over immediacy |
| Uptime? | 99.9% | Redundancy + failover |
| Livestreaming? | Out of scope | Controls scope creep |

## Architecture principle

> Application servers handle lightweight metadata; heavy video data is offloaded directly to blob storage and CDNs.

Every API decision follows from this.

## API design

REST, chosen for public-facing integration simplicity.

**1. Upload initiation** - `POST /v1/videos`
Server reserves a video ID and returns a **pre-signed S3 URL**. The client uploads straight to blob storage. The app server never sees a byte of video. This is the single most important optimization in the design.

**2. Stream** - `GET /v1/videos/{video_id}`
Returns metadata plus a **manifest file URL**. The manifest lists which segments and resolutions exist; the client drives adaptive bitrate streaming from the CDN. The app server is not in the media path.

**3. Watch progress** - `POST /v1/progress/{video_id}`
Millions of writes/second. Fire-and-forget, no waiting for confirmation, into a high-throughput store like DynamoDB. Speed over immediate consistency.

**4. Search** - `GET /v1/search`
Hits a search index. **Cursor-based pagination** with a `next_cursor` token, not offset. Offset pagination hits the "skip 10 million rows" problem where the database must read and discard every skipped row.

## Requirements summary

Functional:
- Upload (web + mobile, up to 256 GB, resumable, raw media stored for the pipeline)
- Stream (global, ABR, first frame < 500ms)
- Search (title/description, paginated, high cardinality)

Non-functional:
- Available during failures; new uploads need not be instantly visible
- 1M uploads/day, 100M DAU
- Multipart upload with chunk-level retries, resume on network failure
- Low bandwidth mode: automatic quality drop, smaller segments for developing regions

## Behind the paywall

The transcoding pipeline itself (the 6-resolutions x N-segments fan-out), storage layout, CDN strategy, and the data model. This is the meat of the YouTube problem and it is all gated.

## Takeaways

1. Pre-signed URLs for upload and CDN manifests for playback mean the API tier only ever moves JSON. That is the whole trick.
2. Async processing is unlocked by one clarifying question: "is eventual consistency fine for new uploads?" A yes turns transcoding from a blocking step into a background job.
3. Cursor pagination is not a nicety at this scale, it is the difference between a query that works and one that scans millions of rows.
4. The interview-question table is a reusable scoping template for any design interview.
