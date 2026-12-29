---- MODULE roundrobin ----
EXTENDS Naturals

\* Three workers share one processor.
VARIABLE
  \* @type: Int;
  turn

Init == turn = 0

Next ==
  IF turn < 2
  THEN turn' = turn + 1
  ELSE turn' = 0

ValidTurn == turn \in 0..2

\* If 0 and 1 keep getting turns, so must 2.
FairTurns ==
  ([]<>(turn = 0) /\ []<>(turn = 1))
    => []<>(turn = 2)
====
