# 0001 · Bound the claim made by a check

Accepted · 2026-12-29 · Retrospective

## Context

A path found by sampling, the absence of a witness up to a bound and full finite exploration answer different questions.

## Decision

Report the scope of each check. Preserve empty initial states, unsupported input and timeouts as distinct diagnostics. Treat a sampled execution as evidence only for the path it witnesses. Keep the existing CLI exit conventions for compatibility.

## Consequences

Consumers must read the diagnostic as well as the exit code. This avoids inferring safety from a timeout or a missing trace. See [coverage](../../COVERAGE.md).
