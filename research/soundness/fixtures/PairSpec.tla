---- MODULE PairSpec ----
EXTENDS Integers
VARIABLES
  \* @type: Int;
  x,
  \* @type: Int;
  y
Init == x = 0 /\ y = 0
X == x' = 1 /\ UNCHANGED y
Y == y' = 1 /\ UNCHANGED x
Spec == Init /\ [][X]_x /\ [][Y]_y
Swap == Init /\ [][Y]_y /\ [][X]_x
\* The intersection permits either update or a self-loop.
Next == X \/ Y \/ UNCHANGED <<x,y>>
One == x + y <= 1
Safe == x \in 0..1 /\ y \in 0..1
====
