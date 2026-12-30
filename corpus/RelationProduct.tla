---- MODULE RelationProduct ----
EXTENDS Integers, Sequences
VARIABLES
  \* @type: Seq(Int);
  q,
  \* @type: Set(Int);
  s,
  \* @type: Int -> Int;
  f
Init == q = <<0>> /\ s = {0} /\ f = [i \in {0} |-> 0]
Move == /\ f'[0] \in s'
        /\ q'[1] = 1
        /\ f' = [i \in {0} |-> q'[1]]
        /\ s' \in {{1}, {2}}
        /\ q' \in {<<1>>, <<2>>}
Next == Move \/ UNCHANGED <<q,s,f>>
Inv == f[0] = q[1] /\ s = {q[1]} /\ q[1] <= 1
Bad == q[1] = 0
====
