---- MODULE RelationOpen ----
EXTENDS Integers
VARIABLE
  \* @type: {n: Int, ready: Bool};
  box
Init == box = [n |-> 0, ready |-> FALSE]
Step == box' = [n |-> 1, ready |-> TRUE]
Move == /\ box'.n > box.n
        /\ box'.ready
        /\ box' \in {[n |-> 1, ready |-> TRUE]}
Open == box'.n > box.n /\ box'.ready
Impossible == box'.n > box.n /\ box'.n <= box.n
Next == Open \/ UNCHANGED box
Inv == box.n >= 0 /\ (box.ready <=> box.n > 0)
Bad == box.n <= 100
====
