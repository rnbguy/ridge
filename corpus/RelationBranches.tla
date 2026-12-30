---- MODULE RelationBranches ----
EXTENDS Integers, Sequences
VARIABLES
  \* @type: Seq(Int);
  q,
  \* @type: Int;
  x
Init == q = <<0>> /\ x = 0
Pick == /\ q'[1] = x'
        /\ (q' = <<1>> \/ q' = <<2>>)
        /\ x' \in 1..2
Bind == \E a \in {3,4}: q'[1] = x' /\ q' = <<a>> /\ x' = a
Open == q' = <<x'>> /\ x' > x
Next == Pick \/ Bind \/ Open
Inv == q[1] = x /\ ENABLED Pick /\ ENABLED Bind /\ ENABLED Open
Bad == x < 5
====
