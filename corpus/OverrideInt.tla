---- MODULE OverrideInt ----
EXTENDS Integers
VARIABLE
  \* @type: Int -> Int;
  f
Init == f = [[i \in Int |-> 0] EXCEPT ![0] = 42]
Next == UNCHANGED f
Correct == f[0] = 42 /\ f[-1] = 0 /\ f[1] = 0
Stale == f[0] = 0
====
