---- MODULE FairProjection ----
VARIABLE
  \* @type: {turn: Bool, done: Bool};
  s
Init == s = [turn |-> FALSE, done |-> FALSE]
Tick == s' = [s EXCEPT !.turn = ~s.turn]
Serve == s.turn /\ ~s.done /\ s' \in {s, [s EXCEPT !.done = TRUE]} /\ s'.done
Next == Tick \/ Serve
Progress == <>s.done
Done == s.done
Weak == WF_Done(Serve) => Progress
Strong == SF_Done(Serve) => Progress
WeakSpec == Init /\ [][Next]_s /\ WF_Done(Serve) /\ WF_s(Tick)
StrongSpec == Init /\ [][Next]_s /\ SF_Done(Serve) /\ WF_s(Tick)
====
