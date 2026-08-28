# 16. How Amazon Lambda Works

**Source:** [How Amazon Lambda Works](https://newsletter.systemdesign.one/p/how-does-aws-lambda-work) - Neo Kim, #55, Sep 2024
**Coverage:** Full article, free. Includes references.

## Why serverless

A two-person startup needed an extremely scalable app in 23 days. Cloud VMs gave them three problems:

1. **Cost** - pay per provisioned VM whether used or not; scaling down needs autoscaling-group setup
2. **Server management** - monthly OS updates, config management
3. **Infrastructure scalability** - traffic management gets complex, capacity planning needed

Lambda: hand over a zip or container image, it runs on events, no provisioning. Lambda handles **10+ trillion requests per month**.

## 1. Scalability

Functions run on a server called the **worker**. Microservices architecture throughout.

- **Invoke service** forwards the request to a worker and returns the result to the caller
- Functions run across many workers, and across **availability zones** for HA
- **Assignment service** tracks which workers are executing a specific function. Runs leader-follower. It answers "is this worker ready for another invocation" and marks workers unavailable on startup errors.

**The fault-tolerance problem:** if worker tracking is lost during a failure, workers get **orphaned** - they keep running, consuming resources, while the system creates new ones.

**Fix:** worker metadata is stored in an external **journal log**. The assignment service leader writes to it; followers read from it. This enables quick failover if the leader dies, resilience against host and network failures, and durable tracking of which workers run which function.

## 2. Performance: microVMs and Firecracker

Workers are **EC2** instances.

Each customer's functions must be isolated, but a dedicated worker per customer wastes resources. So: **microVMs**, lightweight virtual machines, managed by **Firecracker** (a VMM). Firecracker runs many microVMs on a single worker, giving **tenant-level isolation while scaling down**.

The **placement service** sets up new workers: leases workers for a period, monitors worker health, scales workers with traffic. The worker then downloads the function code and initializes it.

## 3. Latency: the cold start problem

**99% of requests are handled by an existing microVM.** Reusing an existing microVM is a **warm start**.

Occasionally microVMs run out of capacity and a new one must be created - a **cold start**. It costs extra time because the microVM must be launched and the code initialized.

**Two optimizations:**

### microVM snapshots

Create a snapshot of a running microVM and restore it when a cold start happens. Instead of delivering code to a worker and initializing it, **an actual running microVM is delivered to the worker**.

**Reduces cold start latency by 90%.**

(This is the mechanism behind Lambda SnapStart.)

### Lazy-loaded container images

Lambda accepts container images. But only a **subset** of the image is needed to start serving requests - the article cites the **Slacker white paper** as proof.

So: chunk the container image so it can be stored and accessed at low granularity, then download **only the subset needed to serve requests**. The container is lazy-loaded, cutting both latency and bandwidth.

Container images consist of layers, so they also find **shared data between layers** for optimal delivery.

## TL;DR architecture

| Component | Role |
|---|---|
| **Invoke service** | Routes requests |
| **Assignment service** | Tracks workers running a specific function (leader-follower, backed by journal log) |
| **Placement service** | Sets up, leases, health-checks, and scales workers |
| **Worker** | EC2 instance running microVMs via Firecracker |
| **Journal log** | Durable worker metadata for failover |

## From the System Design Playbook (condensed)

The playbook version (page 10) adds nothing new but is a good recall list: microservices; workers; a service to set up and lease workers; run across many workers; a service to track workers per function; journal log for fault tolerance; microVMs for tenant isolation; Firecracker; snapshots for 90% cold-start reduction; lazy-loaded container images; shared data between layers.

## Compare with Meta XFaaS (note 07)

Both attack cold starts, from opposite directions:
- **Lambda** makes a cold start **fast** - snapshot a running microVM, lazy-load the image.
- **XFaaS** makes cold starts **rare** - universal worker model, pre-pushed code, locality groups.

Lambda cannot use Meta's approach because its tenants are arbitrary and mutually untrusted, so it cannot pre-push everyone's code to every worker or share JIT artifacts. Meta can, because it owns every function running on the platform. **The isolation requirement determines the optimization strategy.**

## Takeaways

1. The article's own closing line: "this case study shows fundamentals haven't changed much over time". It is a control plane (assignment, placement) plus a data plane (workers), with durable metadata in between.
2. Orphaned resources are the classic failure mode of any leased-worker system. An external durable journal is the standard fix.
3. Snapshot-and-restore beats initialize-from-scratch by an order of magnitude. Ship the running state, not the code.
4. You rarely need the whole container image to start. Lazy loading at chunk granularity is a big, underused win.
5. Firecracker exists because the isolation-vs-density trade-off had no good answer between containers (dense, weak isolation) and VMs (strong isolation, heavy).

## References from the article

- AWS re:Invent 2022 - A closer look at AWS Lambda (SVS404-R)
- AWS Lambda Under the Hood
- AWS Lambda: Resilience under-the-hood
- Slacker: Fast Distribution with Lazy Docker Containers
- Firecracker: Lightweight Virtualization for Serverless Applications
- Improving startup performance with Lambda SnapStart
