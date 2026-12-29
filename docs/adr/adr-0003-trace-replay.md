# 0003 · Independently validate traces

Accepted · 2026-12-29 · Retrospective

## Context

Different checkers can return different valid executions. Even matching exit codes can hide an incorrect witness.

## Decision

Constrain a replay to the reported states, check Init and Next, and require the claimed violation. For temporal traces also check the closing edge and fairness obligations. Use TLC and sTLA+ where the model is finite and supported. Preserve the reference versions and raw evidence outside the source tree.

## Consequences

This costs more than comparing bytes. It tolerates alternative witnesses. The two explicit engines share ancestry, so use independent small oracles too. Replay cannot establish that a reported pass is sound. See [differential testing](../../PORTING.md).
