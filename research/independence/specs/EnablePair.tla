---- MODULE EnablePair ----
EXTENDS Integers
VARIABLES
  \* @type: Int;
  x,
  \* @type: Int;
  y
Init == x = 0 /\ y = 0
Step == x' \in 0..2 /\ y' \in 0..2 /\ x' + y' = 3 /\ x' > x
Next == Step \/ UNCHANGED <<x,y>>
Right == (ENABLED Step) <=> (x < 2)
Wrong == ENABLED Step
====
