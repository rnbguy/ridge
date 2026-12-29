---- MODULE Indexing ----
EXTENDS Integers
VARIABLE
    \* @type: Int;
    x
Init == \E n \in Int : n >= 1 /\ n <= 3 /\ x = n
Next == UNCHANGED x
\* @type: () => (Int -> {value: Int, pair: Seq(Int)});
F == [i \in 1..3 |-> [value |-> i, pair |-> <<i, i+1, i+2>>]]
G == [F EXCEPT ![x].value = 42]
Inv == G[x].value = 42 /\ G[x].pair[x] = 2*x-1
Bad == G[x].value = 41
====
