# 05. How Google Docs Works

**Source:** [How Does Google Docs Work](https://newsletter.systemdesign.one/p/how-does-google-docs-work) - Neo Kim, #84, Aug 2025
**Coverage:** Free preview only, and it cuts off early - right at "How Does Google Docs Work / Here's how it works". The preview is essentially the concurrency-control survey, not the architecture.

## The problem

Collaborative editing over the internet is hard for four reasons:

1. Concurrent changes to the same document must **converge** to the same version.
2. Concurrent changes must **avoid conflicts**.
3. Changes must be visible in **real time** to every user.
4. A user must be able to edit **offline**.

## The design space, in order of increasing sophistication

### Pessimistic locking (rejected)

A central coordinator hands out a lock. Strong consistency, but only one user can write at a time - one document copy is writable, the rest are read-only. That is not collaborative editing. It also cannot support offline edits.

### Latency hiding (the necessary idea)

A network round-trip across the Earth is ~200ms. Waiting for the server on every keystroke is unusable. So: **keep a local document copy per user, apply operations locally for instant responsiveness**, and propagate changes to everyone for consistency. The illusion of lower latency than physics allows.

Every remaining approach is a way of doing latency hiding safely.

### Last-write-wins (rejected)

Resolve conflicts without coordination by applying the most recent update. Simple, but on high-latency networks with concurrent edits it silently loses data. Fine when concurrency is low; wrong here.

### Differential synchronization (rejected)

Keep a per-user copy, track changes locally, send only the **diff** rather than the whole document.

Problems: per-change diff overhead is high, and a diff records *what* changed but not *why*. Without intent, conflict resolution is hard, and manual conflict resolution wrecks the UX.

### Operational Transformation (what Google Docs uses)

**OT** is optimistic concurrency control. Properties:

- Shows document changes without wait times on high-latency networks.
- Multiple copies accept writes simultaneously.
- Automatic conflict resolution - no locks, no user intervention.
- Tolerates divergence between copies and converges them later.

Mental model: an **event-passing mechanism** that ensures every user reaches the same document state even when changes are unsynchronized.

Mechanically: a change does not mutate a character in the document. It **appends an event to a revision log**. The document is rendered by replaying the revision log from the beginning. The document *is* the set of operations.

The cost: OT is genuinely complex to implement correctly.

## Behind the paywall

Everything about the actual architecture. The article says "Google Docs uses a client-server architecture for simplicity. Here's how it works:" and then the wall drops. So the concrete system - server roles, how the revision log is stored and compacted, offline reconciliation, presence/cursors - is all gated.

## Worth knowing alongside (not from the article)

OT's main modern rival is **CRDTs** (Conflict-free Replicated Data Types), which achieve convergence through data structure design rather than transformation functions and do not require a central server to order operations. Figma and many newer collaborative tools use CRDT-family approaches. OT is generally simpler on the wire but harder to prove correct; CRDTs are easier to reason about but carry metadata overhead. Worth mentioning if this comes up in an interview, since the article does not cover it.

## Takeaways

1. The 200ms round-trip is the forcing constraint. Every design decision in collaborative editing is downstream of "you cannot wait for the server on a keystroke".
2. Latency hiding is mandatory; the only question is which convergence mechanism you pair it with.
3. Diffs lose intent. Operations preserve it. That is the whole argument for OT over differential sync.
4. "The document is a replayed log of events, not a mutable buffer" is the mental flip that makes OT click - it is event sourcing applied to a text buffer.
