---- MODULE Sampled ----
EXTENDS Integers
VARIABLE
    \* @type: {n: Int};
    r
Init == r = [n |-> 0]
Next == \E k \in Nat: r' = [n |-> k]
InRange == r.n < 2
Zero == r.n = 0
====
