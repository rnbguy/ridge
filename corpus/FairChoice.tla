---- MODULE FairChoice ----
VARIABLE
  \* @type: {turn: Bool, done: Bool};
  s
Init == s = [turn |-> FALSE, done |-> FALSE]
Tick == s' = [s EXCEPT !.turn = ~s.turn]
Serve == s.turn /\ ~s.done /\ s' \in {s, [s EXCEPT !.done = TRUE]}
Next == Tick \/ Serve
Progress == <>s.done
Weak == WF_s(Serve) => Progress
Strong == SF_s(Serve) => Progress
WeakSpec == Init /\ [][Next]_s /\ WF_s(Serve) /\ WF_s(Tick)
StrongSpec == Init /\ [][Next]_s /\ SF_s(Serve) /\ WF_s(Tick)
====
