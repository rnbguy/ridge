---- MODULE OverrideWindow ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  n
Init == n = 0
Next == n' = 1
Base == [i \in -2..2 |-> i * i + 7]
First == [Base EXCEPT ![0] = 42]
Last == [First EXCEPT ![n] = 1]
Correct == /\ Last[n] = 1
           /\ Last[0] = IF n = 0 THEN 1 ELSE 42
           /\ Last[-2] = 11
Stale == Last[0] = 1
====
