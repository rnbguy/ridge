---- MODULE StepControl ----
EXTENDS RelationalSteps
A == x' = x+1 /\ flag' = (x' = 2) /\ Advance
Step == A \/ UNCHANGED <<x,flag>>
OK == /\ (ENABLED A) <=> (x < 2)
      /\ (ENABLED <<A>>_flag) <=> (x = 1)
      /\ ENABLED [A]_flag
      /\ flag = (x = 2)
InitialBad == ~ENABLED A
Fair == WF_<<x,flag>>(A) => <>flag
====
