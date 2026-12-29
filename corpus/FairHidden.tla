---- MODULE FairHidden ----
VARIABLE
  \* @type: {turn: Bool, flag: Bool, done: Bool};
  s
Init == s = [turn |-> FALSE, flag |-> FALSE, done |-> FALSE]
Tick == s' = [s EXCEPT !.turn = ~s.turn]
Hide == ~s.flag /\ s' = [s EXCEPT !.flag = TRUE]
Next == Tick \/ Hide
Done == s.done
Progress == <>s.flag
Visible == (WF_s(Tick) /\ WF_s(Hide)) => Progress
Hidden == (WF_s(Tick) /\ SF_Done(Hide)) => Progress
VisibleSpec == Init /\ [][Next]_s /\ WF_s(Tick) /\ WF_s(Hide)
HiddenSpec == Init /\ [][Next]_s /\ WF_s(Tick) /\ SF_Done(Hide)
====
