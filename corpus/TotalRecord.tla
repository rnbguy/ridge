---- MODULE TotalRecord ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
F == [i \in Int |-> [val |-> x, flag |-> FALSE]]
G == [F EXCEPT ![x].flag = TRUE]
Inv == G[x].flag /\ G[x+1].val = x /\ ~G[x+1].flag
Bad == G[x+1].flag
====
