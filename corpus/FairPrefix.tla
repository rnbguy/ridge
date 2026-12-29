---- MODULE FairPrefix ----
EXTENDS Integers
VARIABLE
  \* @type: {phase: Int, done: Bool};
  s
Init == s = [phase |-> -1, done |-> FALSE]
Tick == s' = [s EXCEPT !.phase = IF s.phase = 1 THEN 0 ELSE s.phase+1]
Serve == s.phase = 1 /\ s' = [s EXCEPT !.done = TRUE]
Next == Tick \/ Serve
Progress == <>s.done
Weak == (WF_s(Tick) /\ WF_s(Serve)) => Progress
Strong == (WF_s(Tick) /\ SF_s(Serve)) => Progress
WeakSpec == Init /\ [][Next]_s /\ WF_s(Serve) /\ WF_s(Tick)
StrongSpec == Init /\ [][Next]_s /\ SF_s(Serve) /\ WF_s(Tick)
====
