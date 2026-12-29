---- MODULE TotalWrites ----
EXTENDS Integers
VARIABLE
    \* @type: Int;
    x
Init == \E n \in Int : x = n
Next == UNCHANGED x
F == [i \in Int |-> 0]
G == [F EXCEPT ![x] = 41]
H == [G EXCEPT ![0] = 42]
Inv == H[0] = 42 /\ H[x] = IF x = 0 THEN 42 ELSE 41
Bad == H[x] = 41
====
