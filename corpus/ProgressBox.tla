---- MODULE ProgressBox ----
EXTENDS Integers
VARIABLE
  \* @type: {n: Int, ready: Bool};
  box
Init == box = [n |-> 0, ready |-> FALSE]
Tick == /\ box.n < 2
        /\ box' = [n |-> box.n+1, ready |-> box.n=1]
Next == Tick \/ UNCHANGED box
Respond == (box.n = 0) ~> box.ready
Live == WF_box(Tick) => Respond
Equiv == Respond <=> <>box.ready
Conditional == IF WF_box(Tick) THEN Respond ELSE TRUE
Visible == ENABLED <<Tick>>_(box.ready)
Inv == Visible <=> (box.n = 1)
====
