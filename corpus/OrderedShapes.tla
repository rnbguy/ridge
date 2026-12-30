---- MODULE OrderedShapes ----
EXTENDS Integers, Sequences, FiniteSets
VARIABLES
  \* @type: Seq(Int);
  q,
  \* @type: Set(Int);
  s,
  \* @type: Int -> Int;
  f
Init == q = <<0,0>> /\ s = {0} /\ f = [i \in {1,2} |-> 0]
Move == \E n \in 1..3:
          /\ q' = <<n,n+1>>
          /\ s' = {n}
          /\ f' = [i \in {1,2} |-> n+i-1]
Next == Move
Inv == /\ Len(q) = 2 /\ Cardinality(s) = 1
       /\ q[1] \in s /\ q[2] = f[2] /\ q[2] <= 4
Bad == q[2] < 4
====
