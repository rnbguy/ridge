# 0002 · Preserve the original value across representation changes

Experimental · 2026-12-29

## Context

Enumerating whole functions can be expensive. Factoring every collection can also create redundant guards. A trace must still describe one execution.

## Decision

Keep the existing checker as the default. In experimental modes, compute a view after constructing a frame. Reuse the original state selectors for all fields and set memberships. Leave earlier frames intact. Compare fixed, threshold and property-aware policies with the same solver settings.

## Alternatives and consequences

Independent choices per field can fabricate states. A global always-factored policy is a useful baseline. An online policy adds planning cost and can burden the solver. No mode is promoted on speed alone. The [study](../../research/README.md) records limits, including a failed first policy.
