---- MODULE EnabledRecord ----
EXTENDS Integers
VARIABLE
  \* @type: {n: Int};
  s
Init == s = [n |-> 0]
Advance == \E v \in {0,1,2}: s' = [n |-> v] /\ s'.n > s.n
Next == Advance \/ UNCHANGED s
Inv == (ENABLED Advance) <=> (s.n < 2)
Bad == ~ENABLED Advance
====
