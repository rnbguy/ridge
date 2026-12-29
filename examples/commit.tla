---- MODULE commit ----
VARIABLES
  \* @type: Bool;
  readyA,
  \* @type: Bool;
  readyB,
  \* @type: Str;
  decision

Init ==
  /\ readyA = FALSE /\ readyB = FALSE
  /\ decision = "open"

Prepare ==
  /\ decision = "open"
  /\ UNCHANGED decision
  /\ \/ readyA' = TRUE /\ UNCHANGED readyB
     \/ readyB' = TRUE /\ UNCHANGED readyA

Decide ==
  /\ decision = "open"
  /\ UNCHANGED <<readyA, readyB>>
  /\ \/ decision' = "abort"
     \/ readyA /\ readyB /\ decision' = "commit"

Next ==
  \/ Prepare
  \/ Decide
  \/ decision # "open"
     /\ UNCHANGED <<readyA, readyB, decision>>

Agreement == decision = "commit" => readyA /\ readyB
====
