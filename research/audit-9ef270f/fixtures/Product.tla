---- MODULE Product ----
EXTENDS Integers
VARIABLES
  \* @type: Int;
  x,
  \* @type: Int -> Set(Int);
  f
Init == x = 0 /\ f = [j \in {1} |-> {}]
Slow == x' = x + 1
Fast == x' = 2
Next == f' \in [{1} -> SUBSET {0,1}] /\ (Slow \/ Fast)
Flip == f' \in [{1} -> SUBSET {0,1}] /\ (Fast \/ Slow)
Inv == x < 2
====
