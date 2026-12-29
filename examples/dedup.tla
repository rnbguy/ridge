---- MODULE dedup ----
EXTENDS Naturals

\* One request, at most one retry.
VARIABLES
  \* @type: Str;
  wire,
  \* @type: Bool;
  retried,
  \* @type: Int;
  charges

Init ==
  /\ wire = "request"
  /\ retried = FALSE
  /\ charges = 0

Receive ==
  /\ wire = "request"
  /\ wire' = "reply"
  /\ charges' = IF charges = 0 THEN 1 ELSE charges
  /\ UNCHANGED retried

LoseReply ==
  /\ wire = "reply" /\ ~retried
  /\ wire' = "request" /\ retried' = TRUE
  /\ UNCHANGED charges

Finish ==
  /\ wire \in {"reply", "done"}
  /\ wire' = "done"
  /\ UNCHANGED <<charges, retried>>

Next == Receive \/ LoseReply \/ Finish
AtMostOnce == charges <= 1
====
