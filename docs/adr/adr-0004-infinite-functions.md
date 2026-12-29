# 0004 · Retain the body of an infinite function

Accepted · 2026-12-29 · Retrospective

## Context

An integer-indexed function can depend on its argument. A finite table with a fixed default cannot express a square function. A table containing only updates also loses the value at untouched indices.

## Decision

Keep the domain, bound variable, body, captured environment and ordered writes. Check membership in the domain when interpreting applications. For potentially equal symbolic keys, resolve the most recent matching write before evaluating the base expression.

## Consequences

This covers a useful fragment without enumerating the integers. Quantified equality, recursive evaluation and export have limits. A finite trace projection cannot describe the entire function. Keep the [counterexamples](../../ALGORITHMS.md) and [coverage limits](../../COVERAGE.md) visible.
