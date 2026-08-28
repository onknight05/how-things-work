# 14. How Twitter Timeline Works (Frontend Deep Dive)

**Source:** [System Design Interview: Design Twitter/X Timeline - A Frontend Deep Dive](https://newsletter.systemdesign.one/p/system-design-interview-twitter) - Neo Kim & Yangshun Tay, #103, Nov 2025
**Coverage:** Free preview, generous. Cuts off after the pagination section.

**Note:** this is a **frontend** system design article, not the usual backend fan-out-on-write vs fan-out-on-read Twitter question. Different problem entirely.

Guest author is Yangshun Tay - creator of GreatFrontEnd, ex-Meta Staff Engineer, created Blind 75 and Docusaurus 2.

## Why frontend system design is its own discipline

Backend design optimizes query latency and data replication. Frontend design optimizes rendering efficiency, client structure, network utilization, and client-server data consistency.

> For companies with complex, dynamic interfaces - Twitter/X, Netflix, Airbnb, Google Docs, Figma - the frontend client is no longer a thin layer that renders data. It is a distributed system in its own right.

## Two categories of question

**Application-level** - structure an entire product or large feature (Twitter timeline, streaming site, collaborative editor). Tests complex data flows, backend sync, client state, performance at scale. By domain:
- Social media: timeline API, pagination, post formats, performance
- E-commerce/travel: SEO, performance, forms, localization
- Media streaming: streaming protocols, player implementation
- Collaborative apps: real-time collaboration models, conflict resolution

**Component-level** - one self-contained UI piece that looks simple and is not (autocomplete, carousel, modal). Tests accessibility, keyboard navigation, focus management, animation, async edge cases.

## The RADIO framework

- **R**equirements - what problem, what success looks like, functional + non-functional, scope it
- **A**rchitecture - high-level structure and responsibilities; in frontend that is usually data fetching, state management, and view layers, plus how data flows and where caching happens
- **D**ata model - main entities and state, and their relationships
- **I**nterface (API) - both internal (component boundaries, state APIs) and external (REST/GraphQL); each with intention, parameters, response shape
- **O**ptimizations - what is unique or complex, and how to improve for scale and performance

Use it as a checklist, not a linear script. Lead with requirements; A, D, and I are usually discussed together; end with optimizations but revisit earlier areas as new requirements come up.

## Requirements for the Twitter timeline

- Browse a timeline of tweets (text and image)
- Like and retweet
- Click a tweet to view replies
- Infinite scroll loading more tweets
- Create new tweets

## Architecture: two decisions first

### Rendering: SSR vs CSR vs hybrid

- **SSR** - full HTML from the server. Faster first paint, better SEO. Client hydrates to attach event listeners.
- **CSR** - minimal HTML shell + JS bundle; browser fetches and renders. Great interactivity once loaded, slower first load, weaker SEO.
- **Hybrid** - server renders the initial load, client handles dynamic updates (Next.js, Remix).

**Verdict:** timelines are highly personalized, so SSR would only buy performance, not SEO. Twitter likely uses **CSR** because SSR costs infrastructure and the timeline already fetches in under 1s. The benefit does not justify the complexity.

### Navigation: SPA vs MPA

**SPA** wins for Twitter. The reason given is specific and good: most users reach a tweet **from the timeline**, so the tweet's text and media are **already in the client store**. Navigating to the detail page is instant with zero server interaction; replies are fetched after. In an MPA, navigation destroys page state and every transition waits on server-rendered HTML.

### Four layers

**View** - timeline page, tweet detail page, composer. Renders from the store, triggers actions. Goal: fast, interactive, accessible, declarative. (React, Vue, Svelte)

**Store** - source of truth for client state. Holds timeline, tweets, users, composer message in memory. Updates optimistically on user action before syncing with the server. Caches, **normalizes** entities to prevent duplication, triggers re-renders. Decouples UI from backend so the app stays responsive during network delays. In an SPA, initialized once and persisted for the session. (Redux, Zustand, Jotai)

**Data access** - abstracts backend communication: network requests, response parsing, caching policy, retry logic, pagination handling, transformation into store-friendly shapes. Centralizing here means you can change APIs, add batching, or introduce service workers without touching anything else. Also persisted for the session. (RTK Query, TanStack Query, Relay, Apollo)

**Server** - HTTP endpoints. Defines the data model and business rules; relies on the frontend for presentation, caching, responsiveness.

## API design

```
GET  /timeline?count=10&cursor=abc
GET  /tweets/{id}                      (public; personalized fields if session cookie present)
POST /tweets
POST /media/upload                     (returns media object ID, or a pre-signed URL)
POST /tweets/{id}/like
POST /tweets/{id}/retweet
```

**Security note worth remembering:** the user's ID must **not** be in the request and must not be the source of truth for identity - it can be spoofed. Derive identity from the session cookie.

Media flow: upload to blob storage first, get an ID, include the ID in the `POST /tweets` payload.

## Data model: normalization

**Tweet** - text, author, timestamps, engagement counts, media. Stored normalized: author and media as separate entities referenced by ID.

**User** - name, username, avatar, verification, relationship flags. Shared across many tweets and surfaces, so cached globally.

**Timeline** - an ordered **list of tweet IDs** plus pagination info. Older tweets append on scroll; newer tweets prepend when stale.

**Why normalize:** a tweet might nest a user object for the author, another for a retweet, another for a reply. Duplicated, a display-name change would require updating every copy. Normalized, you update one user entry and every referencing component reflects it. It also simplifies pagination, deduplication, and cache merging.

**Where to normalize:** either side. If your users have weak devices, normalize on the server. **As of 2025 Twitter normalizes timeline data on the server and sends a compact payload.**

## Optimizations

### UX

**Loading states** - Twitter uses a single spinner, but **skeleton placeholders** (gray blocks shaped like tweets) are better: they preserve layout stability and make loading feel shorter because the structure is already there.

**Error handling** - transient failures get an inline error bar or non-blocking toast with retry. Severe failures (empty feed from an API error) get a fallback UI explaining what happened with recovery options. Twitter shows a "Retry" button rather than a blank page.

### Performance

**Code splitting** - three specific axes:
- **Relevance**: load only the JS for tweet formats actually in the timeline (text, image, video, ads each have different code)
- **Interaction**: load on demand - emoji picker on emoji-button click, hashtag autocomplete, hover profile cards
- **Navigational**: tweet detail page loads on click, not bundled with the timeline

Combined with prefetching likely-next chunks in the background.

**List virtualization** - render only tweets in the viewport, using invisible `<div>`s so scrollbars stay correct. Off-screen elements are recycled or unmounted. Keeps frame rates high, prevents layout thrashing.

**Optimistic updates** - reflect the action before the server confirms. Like a tweet: heart fills and count increments immediately, request goes out in parallel, roll back on failure. The normalized store is what makes this clean: update `likedCount` +1 and `likedByUser` true in **one place**, and every view showing that tweet updates. No hunting for duplicate copies.

**Media rendering**
- **Lazy loading**: never fetch or decode media until near the viewport. `loading="lazy"` for basics, **IntersectionObserver** for loading slightly before it appears. Videos/GIFs load a poster frame first.
- **Sizing**: request multiple resolutions, serve by device type, screen density, and layout size via `<img srcset>` / `<picture>`. Adaptive bitrate for video.
- **Perceived performance**: progressive image decoding and blurred low-res placeholders (LQIP / blurhash) plus skeleton loaders and smooth transitions.

### Pagination

**Offset-based** (`?offset=20&limit=10`): simple, but as new tweets are inserted the offsets shift, producing duplicates and missing items. Also degrades badly for large offsets since the database skips an increasing number of records.

**Cursor-based** ("the next 10 after tweet ID X"): stable and efficient regardless of dataset size or ordering at query time. Works with frequently-updated data where tweets appear and get deleted or re-ranked constantly. Enables **bidirectional** navigation - load newer tweets at the top and older at the bottom without refetching or skipping.

**Verdict: cursor-based**, combined with infinite scroll and background prefetching.

## Behind the paywall

Whatever follows pagination - likely real-time updates, accessibility deep dive, and further optimizations.

## Takeaways

1. RADIO is a genuinely useful mnemonic for structuring any design interview answer, frontend or not.
2. **Normalization is the load-bearing decision in a client store.** Optimistic updates, cache merging, and consistent multi-view rendering all fall out of it.
3. The SPA argument here is specific and worth reusing: shared client store means the data for the next page is already loaded.
4. Code splitting by relevance/interaction/navigation is a much sharper framing than "split by route".
5. Never trust a user ID in the request body. Derive it from the session.
6. Cursor pagination shows up in five of these nineteen articles. It is the default for any feed.
