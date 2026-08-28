# 17. How Zoom Works

**Source:** [5 Reasons Why Zoom Was Able to Support 300 Million Video Calls a Day](https://newsletter.systemdesign.one/p/zoom-architecture) - Neo Kim, #28, Dec 2023
**Coverage:** Full article, free. Short (4 minutes) but every point is load-bearing.

## The thesis

Zoom's architecture is notable for what it **does not** do on the server. Almost every decision moves work to the client or off the server entirely.

## 1. Video streaming: Scalable Video Coding

Different devices need different resolutions (resolution = pixels per frame). **Adaptive streaming** adjusts by device type and bandwidth.

The naive approach - send many separate streams at different resolutions - does not scale.

**SVC** instead sends **a single video stream divided into hierarchical layers**, each layer carrying a different resolution.

Mental model: a video in Lego blocks. Lower blocks are the basic picture; upper blocks add detail.

The receiving client **decodes only the layers matching its device**.

Wins:
- Lower bandwidth (one stream, not many)
- Lower server CPU (no encoding/decoding of many streams)
- Scales well, low latency

## 2. Video processing: on the client, not the server

They **separate stream processing from routing**. Processing video on the server does not scale. So the server only routes; **the client processes**.

## 3. Video routing: no server-side compositing

They do **not** combine participants' video streams on the server. Each participant's stream is sent separately to the client, and the client decodes them.

This avoids **transcoding** (converting video to a different format) on the server entirely.

They do **multimedia routing** for low latency: a **multimedia router** finds the best network paths between call participants.

## 4. Monitoring quality of service

Networks are unreliable, especially on mobile. The **client** monitors QoS by measuring **packet loss and latency**, then optimizes the stream using proprietary algorithms.

Again: the measurement and the adaptation both live on the client.

## 5. Network awareness

- **UDP** as the primary transport - lightweight and connectionless. The article's analogy: sending postcards with no delivery confirmation. Video needs speed more than reliability.
- **TCP, HTTPS, and HTTP as fallbacks** for consistent experience through restrictive networks.
- **Peer-to-peer for 2-participant calls** - reduces server load and lowers latency. No reason to route through a server when there are only two endpoints.
- Client-server architecture otherwise, microservices on **AWS**.
- Client connects to the **closest data center**.
- Servers are grouped into **meeting zones**, and a **zone controller** manages all activity within a zone.

## The article's closing line

> They engineered Zoom for video streaming by keeping its architecture simple.

## Takeaways

1. Every one of the five reasons is a variation on **do less on the server**: one layered stream instead of many, client-side processing, no compositing, no transcoding, client-side QoS, P2P when possible. That consistency is the actual lesson.
2. SVC is the key enabling technology. It converts "N resolutions = N streams" into "N resolutions = N layers of one stream", which is what makes server-side simplicity possible.
3. UDP with TCP/HTTPS fallback is the standard real-time media transport pattern. Prioritize latency, fall back for reachability.
4. P2P for the 2-participant case is an easy optimization that covers a large share of real calls.
5. Server-side compositing is the thing that makes video conferencing expensive. Zoom's answer was to never do it.

## References from the article

- Here's How Zoom Provides Industry-Leading Video Capacity
- How Zoom's Unique Architecture Powers Your Video First UC Future
- Zoom Expands with Equinix to Future-Proof and Scale Its Video-First, Cloud-Native Architecture
- Scalable video coding (SVC)
