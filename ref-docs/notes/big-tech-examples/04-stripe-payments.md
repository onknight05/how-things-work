# 04. How Stripe Payment Integration Works

**Source:** [Designing a Payment Backend with Stripe Integration](https://newsletter.systemdesign.one/p/design-a-payment-system) - Hayk Simonyan & Neo Kim, #152, Jun 2026
**Coverage:** Free preview only. Cuts off at "Database Schema to Enforce Correctness". The preview is unusually generous - most of the conceptual content is here.

## The framing

> The core challenge is NOT performance or feature richness, but correctness under failure. Every design decision must answer: what happens when this component fails mid-transaction?

A bug here does not degrade UX, it makes real money disappear.

## Three ways to accept payments

| Option | What it means | When it makes sense |
|---|---|---|
| **Build your own processor** | Direct card-network connections, acquiring licenses, PCI DSS Level 1, own fraud detection, issuer relationships | Only past billions in annual volume. Licenses alone take 12-24 months and cost millions. Amazon, Uber, Airbnb have done this for parts of their stack |
| **Use a PSP** (Stripe, Adyen, Braintree, PayPal) | They own card-network integration, banking, fraud, PCI, global methods. ~2.9% + $0.30 | Right answer for almost everyone. Even Shopify built Shopify Payments on top of Stripe rather than connecting directly |
| **No-code checkout** (Stripe Checkout, payment links) | Hosted page, redirect, near-zero backend | Single product, donations, prototypes. Limited customization, no real-time event control |

## How money actually moves

Six entities: cardholder, merchant, PSP, acquiring bank (merchant's), card network (Visa/MC), issuing bank (cardholder's).

### Phase 1: Authorization (1-3 seconds)

1. Backend creates a **PaymentIntent** via Stripe's API, returns a `client_secret` to the frontend.
2. Customer enters card details into **Stripe Elements** - iframes hosted by Stripe that look like part of your site. `Stripe.js` (loaded from Stripe's servers, mandatory) tokenizes the card so the **PAN never reaches your server**.
3. Stripe formats an **ISO 8583** authorization message to the acquiring bank.
4. Acquirer identifies the network via the **BIN** (first 6-8 digits) and forwards.
5. Network routes to the issuing bank: validity, funds, CVV/AVS match, fraud models.
6. Issuer returns a two-digit response code back through the chain.
7. If approved, a **hold** is placed. No money has moved.

Mastercard averages 130ms of network time; full round-trip is 1-3s. Visa peaks at 56,000+ messages/second.

**PaymentIntent states:** `requires_payment_method` -> `requires_action` (3DS challenge in the bank app) -> `processing` -> `succeeded`. The old "send a charge and hope" model does not survive 2FA and fraud checks.

### Phase 2: Capture (immediate or delayed)

Capture tells the acquirer to finalize the authorized amount.

- Digital goods / subscriptions: immediate (`capture_method: automatic`, Stripe's default).
- Physical goods, hotels, ride-hailing: delayed until fulfillment.
- You can capture <= the authorized amount, never more.
- Holds last 5-10 days typically. Visa allows 10 days e-commerce, up to 31 for lodging.

**The engineering trap:** if you do not capture within ~7 days the issuer may drop the hold. Your state machine must treat `AUTHORIZED` and `CAPTURED` as genuinely distinct states, and you need a background job to find payments stuck in `AUTHORIZED` and expire them. Otherwise your capture call fails against a hold that no longer exists.

### Phase 3: Clearing and settlement (T+1 to T+3)

End of business day: captured transactions are batched to the network for clearing. The network computes fees and exchanges files overnight. Settlement is when funds actually move: issuer -> network -> acquirer -> merchant account. "T" is the transaction date. Stripe US default is T+2; new accounts usually have an initial 7-14 day hold.

### Fee split on a $100 US online transaction (2.9% + $0.30)

- **Interchange ~$2.05** -> issuing bank. Largest cut. Covers their risk and funds card rewards.
- **Assessment ~$0.16** -> card network, for the rails.
- **Markup ~$0.70** -> Stripe, for API/security/infrastructure.

## Requirements

**Functional (6 categories):** one-time payments + saved methods; accepting payments incl. marketplace split payments; full/partial refunds through a dedicated refund state machine; subscriptions with proration, trials, and Smart Retries; reliable webhook processing (webhooks are the **source of truth** for status); the whole lifecycle modeled as an enforced finite-state machine.

**Non-functional - this is where payments diverge from normal backends:**

- **Exactly-once processing.** True exactly-once is impossible in distributed systems (Two Generals). The practical implementation is **at-least-once delivery + idempotent processing + reconciliation**.
- **99.999% uptime** is the bar Stripe itself holds.
- **Idempotency at every layer:** client->backend, backend->Stripe, webhook processing.
- **Consistency over availability.** One of the few domains where CAP should tilt hard to C. Shopify, Uber, and Airbnb all use ACID SQL for core payment data.

**Scale for a mid-to-large platform:** 100k payments/day generates 500k-1M webhook events/day (5-10 events per payment). Stripe default rate limit is 100 req/s per account, 25 req/s per endpoint. Target < 5s end-to-end payment API latency including the Stripe round-trip, < 100ms internal service-to-service.

## High-level architecture (7 components)

**1. Payment API service** - synchronous entry point. Validates, checks idempotency keys against the DB, creates/retrieves the payment record, creates the PaymentIntent, returns `client_secret`. **Never blocks on downstream processing.** Create record, dispatch work, return.

**2. Stripe integration layer** - the PSP adapter. All Stripe-specific calls behind one uniform interface: error mapping, idempotency keys on every POST, timeouts. Airbnb literally calls this the "PSP adapter". Adding Adyen later touches only this layer.

**3. Payment database** - system of record. Two tables with different jobs:
- `payments`: mutable current state, optimized for queries
- `payment_events`: append-only immutable log of every state change, optimized for audit, debugging, reconciliation

Same SQL database, updated in the same transaction.

**4. Webhook receiver** - does exactly three things: verify the Stripe signature (HMAC-SHA256 via `Stripe-Signature`), store the raw event, return 200 OK. Stripe times out at ~20s. Zero business logic; it enqueues and gets out.

**5. Message queue** (Kafka/SQS/RabbitMQ) - decouples receipt from processing, at-least-once delivery. Uber runs their payment platform's async stream processing on Kafka. Supports the **transactional outbox pattern**: the outbox record is written in the same transaction as the state change, then relayed to the queue by a separate process.

**6. Background workers** - four categories: webhook event processing (idempotent state transitions), retry workers (exponential backoff on failed PSP calls), a daily reconciliation worker (internal records vs Stripe's), and a stuck-payment detector that alerts on payments sitting in intermediate states.

**7. Ledger** - double-entry bookkeeping. Every money movement is a balanced debit/credit pair. Uber built their next-gen payment platform on this explicitly for auditability. Stripe's own ledger logs ~5 billion money-movement events daily. **Append-only**: corrections are reversing entries, never updates or deletes.

## Behind the paywall

The database schema that enforces correctness, the idempotency key / recovery point / atomic phases pattern, the full webhook + state machine design, and the HA approach for 99.999%. The preview describes what these sections cover but not how.

## Takeaways

1. Webhooks are the source of truth, not your synchronous API response. Design around that inversion.
2. `AUTHORIZED` and `CAPTURED` are different states with different failure modes and a hard deadline between them. Collapsing them is a classic bug.
3. The receiver/worker split exists because of a 20-second timeout. Store raw, ack, process later.
4. Exactly-once is a lie you implement as at-least-once + idempotency + reconciliation. All three, not two.
5. Immutable append-only log alongside mutable current state, written in one transaction, is the pattern that makes payment bugs debuggable after the fact.
