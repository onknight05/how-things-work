# 07. How Meta Serverless Works

**Source:** [How Meta Serverless Handles 11.5 Million Function Calls per Second](https://newsletter.systemdesign.one/p/serverless-architecture) - Neo Kim, #94, Oct 2025
**Coverage:** Free preview. Covers the three problems and three of the solutions; cuts off after "Peak Traffic".

The system is **XFaaS**, Meta's internal function-as-a-service platform, described as a "hyperscale distributed operating system".

## Why FaaS at all

Engineers were writing infrastructure code for every new service. Some services need heavy concurrent processing at peak (scheduling notifications, thumbnail creation), and pre-allocated infrastructure does not scale dynamically. FaaS lets engineers write only code.

Mental model: **a job queue managed by someone else**.

## Why the naive approach fails

"Add servers, put a load balancer in front" breaks in three ways.

### 1. Cost efficiency

- A load balancer keeps servers running even when idle. Restarting beats idling for cost.
- Idle functions consume memory if kept warm.
- **81% of functions are invoked at most once per minute**, and most run for under a minute.
- Functions run in separate **Linux processes** for data isolation within a worker (an idle Linux process is cheap; an idle VM is not).

The arithmetic they use:
- 144 servers idle for 10 minutes = 1 server-day wasted
- 144 servers idle for 10 minutes = 1 extra machine needed for the same throughput
- At Meta's scale: **33,400 extra servers** to hit the same throughput

Idle time is the cost problem.

### 2. Latency (cold starts)

A **cold start** is creating a new VM to serve a request. It costs: starting the VM, downloading the container image and function code, initializing the container, initializing the language runtime and function code, and JIT compilation.

And it recurs: if a container is shut down because the function went unused, the next call pays the cold start again. Shutting down too early trades cost for latency.

### 3. Availability

Load spikes can overload the **backend services the functions call**, not just the FaaS platform. High load variance means you must scale the routing/discovery layer, process functions without triggering retry storms, and degrade gracefully on function errors.

## How XFaaS solves it

### 1. Cold start: the universal worker model

Functions run on servers called **workers**.

- Workers are grouped into **namespaces by programming language**. Each worker only ever receives code it can execute, which is both faster and gives physical isolation for security.
- Within a namespace, **any worker can run any function in that language**. That is the *universal worker model*, and it is what kills most cold starts - there is almost always a compatible warm worker.
- But each server runs only a **subset** of functions, which keeps the JIT-compiled code cache small and effective.
- **Locality groups**: workers that often run the same functions are grouped within a namespace. Lower memory use, better JIT code reuse.
- **Pre-push**: function code and container images are pushed onto the worker's SSDs ahead of time. No repeated downloads, always-active runtime.
- **Cooperative JIT compilation**: only specific workers compile new function code, then broadcast the compiled artifact to all workers. Compilation happens once globally instead of once per worker.

### 2. Backend service protection: backpressure throttling

Functions call downstream services, and a spike can take those down.

- A rate limiter throttles on a **backpressure signal** from the backend service (tracking error rate, latency, capacity).
- The mechanism is explicitly modeled on **TCP congestion control**: slowly increase request rate, throttle again on congestion detection.
- Only functions that call backend services are throttled, so unrelated work is unaffected.
- Concurrency to a backend is also capped: start with few concurrent function requests so the backend can warm its cache before taking full load.

### 3. Peak traffic: quotas and deferral

- Per-function limits on invocation count and resource usage; throttled past the limit. No single function can eat the fleet.
- Function execution is **distributed across data centers** to spread load.
- **Low-priority functions are delayed until low-traffic hours** - they run only when there is spare capacity. This is the piece that a request-driven FaaS like Lambda does not do, and it is only possible because Meta owns both sides.
- Most services are stateless and replicated; stateful ones are partitioned and replicated.

## Behind the paywall

Whatever comes after "Peak Traffic" - likely discovery/routing layer scaling and the reliability story.

## Compare with AWS Lambda (see note 16)

Both solve cold start, but differently. Lambda uses **microVM snapshots and lazy-loaded container images** to make a cold start fast. XFaaS uses the **universal worker model plus pre-pushed code** to make cold starts rare. Lambda optimizes the cold path; Meta eliminates it. Meta can do this because its function population is known and internal; AWS cannot, because its tenants are arbitrary and mutually untrusted.

## Takeaways

1. At FaaS scale, idle time is the dominant cost. 81% of functions run at most once a minute, so the platform is mostly waiting.
2. The universal worker model is the central idea: pool workers by language, not by function, and cold starts mostly stop happening.
3. Compile once, distribute the artifact. Cooperative JIT is an obvious win once you see the redundancy.
4. Protecting *downstream* services is a first-class FaaS concern. Autoscaling functions is a load amplifier pointed at everything they call.
5. Deferring low-priority work to off-peak is free capacity if your workload allows it.
