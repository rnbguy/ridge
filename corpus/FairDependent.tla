---- MODULE FairDependent ----
VARIABLES
  \* @type: {turn: Bool, done: Bool};
  s,
  \* @type: Bool;
  ack
Init == s = [turn |-> FALSE, done |-> FALSE] /\ ack = FALSE
Tick == s' = [s EXCEPT !.turn = ~s.turn] /\ UNCHANGED ack
Serve == s.turn /\ ~ack /\ s' \in {s, [s EXCEPT !.done = TRUE]} /\ ack' = s'.done
Next == Tick \/ Serve
vars == <<s,ack>>
Progress == <>ack
Weak == WF_vars(Serve) => Progress
Strong == SF_vars(Serve) => Progress
WeakSpec == Init /\ [][Next]_vars /\ WF_vars(Serve) /\ WF_vars(Tick)
StrongSpec == Init /\ [][Next]_vars /\ SF_vars(Serve) /\ WF_vars(Tick)
====
