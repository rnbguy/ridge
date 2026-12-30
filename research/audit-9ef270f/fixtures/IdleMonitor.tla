---- MODULE IdleMonitor ----
EXTENDS Idle
VARIABLES
  \* @type: Int;
  prev,
  \* @type: Bool;
  taken
Start == Init /\ prev = 0 /\ taken = FALSE
Step == Next /\ prev' = x /\ taken' = TRUE
Moved == ~taken \/ prev # x
AtOne == ~taken \/ x = 1
AtZero == ~taken \/ x = 0
====
