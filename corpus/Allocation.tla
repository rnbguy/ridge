---- MODULE Allocation ----
EXTENDS Integers
VARIABLES
  \* @type: Int -> Set(Int);
  slots,
  \* @type: Int;
  turn
Init == /\ \E a \in [1..2 -> SUBSET {1,2}]: slots = a
        /\ turn = 0
Next == /\ slots' = [slots EXCEPT ![3] = @ \union {1}]
        /\ turn' = 1
Valid == DOMAIN slots = 1..2 /\ slots[1] \subseteq {1,2} /\ slots[2] \subseteq {1,2}
Same == turn = 0 \/ slots[1] = slots[2]
====
