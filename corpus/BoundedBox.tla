---- MODULE BoundedBox ----
EXTENDS Integers
VARIABLE
  \* @type: {n: Int, ready: Bool};
  box
Init == box = [n |-> 0, ready |-> FALSE]
Move == /\ box' \in {[n |-> 1, ready |-> TRUE]}
        /\ box'.n > box.n
        /\ box'.ready
Next == Move \/ UNCHANGED box
Inv == (ENABLED Move) <=> (box.n = 0)
Bad == ENABLED Move
Live == WF_box(Move) => <>box.ready
FalseLive == SF_box(Move) => []~box.ready
====
