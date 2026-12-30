---- MODULE RelationalSteps ----
EXTENDS Integers
VARIABLES
  \* @type: Int;
  x,
  \* @type: Bool;
  flag
Init == x = 0 /\ flag = FALSE
Advance == /\ x' > x /\ x' <= x+1 /\ x' <= 2
           /\ (flag' <=> (x' = 2))
Next == Advance \/ UNCHANGED <<x,flag>>
Inv == /\ (ENABLED Advance) <=> (x < 2)
       /\ (ENABLED <<Advance>>_flag) <=> (x = 1)
       /\ ENABLED [Advance]_flag
       /\ flag = (x = 2)
InitiallyFalse == ~ENABLED Advance
Bad == ~flag
Live == WF_<<x,flag>>(Advance) => <>flag
Stuck == <>flag
====
