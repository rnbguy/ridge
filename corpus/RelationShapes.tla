---- MODULE RelationShapes ----
EXTENDS Integers, Sequences, FiniteSets
VARIABLES
  \* @type: Seq(Int);
  q,
  \* @type: Set(Int);
  s,
  \* @type: Int -> Int;
  f
Init == q = <<0,0>> /\ s = {0} /\ f = [i \in {1,2} |-> 0]
Move == /\ q'[1] = f'[1]
        /\ q'[2] = f'[2]
        /\ f'[1] \in s'
        /\ f'[2] = f'[1]+1
        /\ Cardinality(s') = 1
        /\ 2 = Len(q')
        /\ s' \subseteq {1,2,3}
        /\ DOMAIN f' = {1,2}
Next == Move
Inv == /\ Len(q) = 2 /\ Cardinality(s) = 1
       /\ q[1] \in s /\ q[2] = f[2] /\ q[2] <= 4
       /\ ENABLED Move
Extended == Append(q, 9)
Bad == q[2] < 4
====
