---- MODULE FairExists ----
VARIABLE
  \* @type: {turn: Bool, done: Bool};
  s
Init == s = [turn |-> FALSE, done |-> FALSE]
Tick == s' = [s EXCEPT !.turn = ~s.turn]
Serve == \E b \in BOOLEAN: IF s.turn THEN s' = [s EXCEPT !.done = b] ELSE UNCHANGED s
Next == Tick \/ Serve
Progress == <>s.done
Done == s.done
Weak == (WF_Done(Serve) /\ WF_s(Tick)) => Progress
Strong == (SF_Done(Serve) /\ WF_s(Tick)) => Progress
WeakSpec == Init /\ [][Next]_s /\ WF_Done(Serve) /\ WF_s(Tick)
StrongSpec == Init /\ [][Next]_s /\ SF_Done(Serve) /\ WF_s(Tick)
====
