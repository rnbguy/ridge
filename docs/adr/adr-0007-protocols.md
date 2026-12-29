# 0007 · Preserve correlations in protocol models

Experimental · 2026-12-29

## Context

A module instance can export the same operator name as a dependency with a different substitution. Re-expanding each call and enumerating every possible function into a set of records made even fast-sync initialization expensive.

## Decision

Resolve public names through the root SANY export list. Share lowered bodies only within one arena and substitution environment. Keep inference for missing state annotations opt-in. Legacy record mode checks overlapping field types and preserves the actual fields of each value.

For finite record-valued functions in packed initialization, allocate one bounded selector per key. A selector chooses a complete record. Independent choices for its fields would admit impossible combinations. Split small message domains under their original selectors before applying a transition. Preserve replacement guards when sharing large EXCEPT updates.

Cache a value together with its relative undefinedness condition. Apply that condition under the caller's guard on every reuse. Check primed reads separately from unprimed reads of a shared node.

## Consequences

The [upstream suite](../../research/upstream/README.md) checks original invariants and separately forces violations for replay. A bounded pass cannot rule out deeper bugs. Explicit products, witness partitions and branch splitting have finite budgets. Report incomplete work as unresolved. Keep the explicit checkers independent of Ridge's symbolic verdict.
