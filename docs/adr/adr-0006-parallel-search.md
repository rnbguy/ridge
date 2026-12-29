# 0006 · Keep parallel search opt-in

Experimental · 2026-12-29

## Context

Incremental checking, independent simulation paths and alternative encodings have different costs. Sharing an incremental solver between workers would also share the assertion stack and model lifetime.

## Decision

Use native Blood tasks for independent searches. Treat the Z3 service as shareable only because every task constructs, consumes and drops its own context. Never transfer a context handle or a borrowed Z3 string between tasks.

- Set SAT and SMT thread counts before assertions and verify the configured values.
- Assign simulation seeds by global path index. Collect results in bounded batches and publish them in order so an earlier failure wins.
- Race two representations with `race_ok`. Reject empty initial frontiers and incomplete passes. Only the winning report reaches the filesystem. Check for cancellation between frames.

## Consequences

Keep one thread as the default. Reject nested parallel modes to limit oversubscription. A race gives no independent assurance of correctness. A consensus policy could detect disagreements at the cost of waiting for both workers. The [protocol experiments](../../research/README.md) instead replay selected witnesses with TLC and sTLA+. An in-flight Z3 call can delay cancellation until it returns or reaches its query timeout.
