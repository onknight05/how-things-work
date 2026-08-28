# 09. How Spotify Works

**Source:** [System Design Interview Question: Design Spotify](https://newsletter.systemdesign.one/p/spotify-system-design) - Neo Kim & Hayk Simonyan, #93, Oct 2025
**Coverage:** Free preview. Covers requirements, capacity planning, high-level architecture, and the read workflow. Cuts off at the write (upload) workflow.

## Scope

500k users, ~30M songs. Requirements: artists upload songs; users search and play; playlists; profiles; basic monitoring.

Audio: **Ogg and AAC** at multiple bitrates for adaptive streaming:
- 64 kbps - mobile data saving
- 128 kbps - standard
- 320 kbps - premium

One song at standard quality is ~3MB.

Main constraints: fast playback start, minimal rebuffering, straightforward operations. Rebuffering is handled by adaptive quality switching.

## Capacity planning

| Item | Calculation | Result |
|---|---|---|
| Song storage | 3MB x 30M songs | **~90 TB raw**, 2-3x with replicas + re-upload versioning |
| Song metadata | ~100 bytes x 30M | ~3 GB |
| User metadata | ~1KB x 500k | ~0.5 GB |
| Per-stream bandwidth | 3.5 min avg listen at 128-160 kbps | 3-4 MB per stream |
| Daily volume | 10-15 songs/user/day | significant egress cost |

**The insight: audio dominates both storage and bandwidth. Metadata is a rounding error.** Everything in the design follows from keeping audio out of the application path.

## Architecture

```
Mobile client
   |  REST (metadata only)
Load balancer  (round-robin / least-connections, 30s health checks)
   |
Stateless API servers  --> SQL database (song metadata)
   |                       (JWT validation, signed-URL generation,
   |                        circuit breakers, connection pooling)
   |
   +--> signed URL --> Blob storage (S3) / CDN --> audio streamed directly to client
```

**1. Client.** UI, search, playback controls, playlists. REST for metadata. Streams audio **directly from blob storage or CDN using signed URLs**. Caches recently played songs locally for instant replay. Retry logic on API calls; pauses playback on network loss rather than failing.

**2. Load balancer.** Round-robin or least-connections. Health checks every 30s, unhealthy instances pulled from rotation. Matters most during album-release traffic spikes. Enables zero-downtime deploys.

**3. API layer.** Stateless. Validates JWTs, queries metadata, generates signed URLs, records analytics. Reliability patterns: **circuit breakers** on DB connections (stop calling a failing dependency, prevent cascading failure), **connection pooling** (reuse rather than create per request), and **fallback responses** for non-critical features when dependencies are down.

**4. Blob storage.** S3-style object storage, files organized as `/artist/album/song.ogg`, accessed via signed URLs that expire after a few hours. Unlimited scale, built-in durability, cheap for large files, replicated across regions.

Trade-off named: higher latency than local storage and meaningful egress cost. HDFS is the alternative, but blob storage is more managed and reliable for this use case.

## Read workflow (play a song)

1. User hits play -> `GET /songs/{id}`
2. API server validates the JWT
3. API server queries SQL for song metadata
4. API server generates a **signed URL** for blob storage
5. Client fetches audio chunks via **HTTP range requests** directly from blob storage, using **HLS or DASH** for adaptive streaming - smooth playback, automatic bitrate switching, broad device compatibility
6. Client periodically `POST /songs/{id}/play` for play counts and listening time

Note that steps 1-4 are all metadata; the actual bytes in step 5 never touch a Spotify API server.

## Behind the paywall

The write workflow (artist uploads a song): the transcoding pipeline into multiple bitrates, ingestion, and presumably search indexing, playlists, and recommendations.

## Takeaways

1. Same core pattern as YouTube (note 02): the API tier moves JSON and hands out signed URLs; the CDN moves the payload. When a design is dominated by one asset class, get that asset class off the app servers.
2. Signed URLs with short expiry are how you get direct-to-storage access without making the bucket public.
3. Range requests + HLS/DASH is the standard adaptive-streaming stack for both audio and video.
4. Encoding at 3 bitrates up front is a storage cost you pay once to avoid transcoding on every request.
5. Circuit breakers plus fallbacks for non-critical features is the difference between a degraded app and a dead one.
