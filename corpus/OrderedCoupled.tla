---- MODULE OrderedCoupled ----
EXTENDS Integers
VARIABLES
  \* @type: Int;
  a,
  \* @type: Int;
  b,
  \* @type: Int;
  c,
  \* @type: Int;
  y
Init == /\ a = 0 /\ b = 0 /\ y \in {-4, 7} /\ c = y
Next == /\ a < 121
        /\ a' = a+1 /\ b' = b+2*a+1 /\ c' = c+3*b+3*a+1
        /\ UNCHANGED y
Inv == b = a*a /\ c = y+a*a*a
Bad == c < y+8
====
