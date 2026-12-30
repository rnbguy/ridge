---- MODULE SetMachine ----
EXTENDS Integers
VARIABLE
  \* @type: Set(Int);
  s
Init == s = {0}
Next == s' = (s \cup {1,2}) \ {2}
Inv == 0 \in s /\ s \subseteq 0..1
Bad == 1 \notin s
====
