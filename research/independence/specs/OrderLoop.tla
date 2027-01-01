---- MODULE OrderLoop ----
EXTENDS Integers
VARIABLES
  \* @type: Set(Int);
  s,
  \* @type: Int -> Int;
  f
Init == s = {1,2} /\ f = [i \in 1..2 |-> 10*i]
Next == UNCHANGED <<s,f>>
Live == <>(3 \in s)
====
