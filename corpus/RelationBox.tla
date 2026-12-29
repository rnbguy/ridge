---- MODULE RelationBox ----
EXTENDS Integers
VARIABLE
  \* @type: {n: Int, ready: Bool};
  box
Init == box = [n |-> 0, ready |-> FALSE]
Step == box' = [n |-> 1, ready |-> TRUE]
Next == Step \/ UNCHANGED box
Move == /\ box'.n > box.n
        /\ box'.ready
        /\ box' \in {[n |-> 1, ready |-> TRUE]}
Open == box'.n > box.n /\ box'.ready
Impossible == box'.n > box.n /\ box'.n <= box.n
Inv == /\ (ENABLED Move) <=> (box.n = 0)
       /\ ENABLED Open
       /\ ~ENABLED Impossible
Bad == ENABLED Move
Live == WF_box(Move) => <>box.ready
FalseLive == WF_box(Impossible) => <>box.ready
====
