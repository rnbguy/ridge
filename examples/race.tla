---- MODULE race ----
VARIABLES
  \* @type: Bool;
  alice,
  \* @type: Bool;
  bob

Init == alice = FALSE /\ bob = FALSE

\* Alice ignores Bob. Can both enter?
Next ==
  \/ alice' = TRUE /\ UNCHANGED bob
  \/ ~alice /\ bob' = TRUE /\ UNCHANGED alice
  \/ alice /\ alice' = FALSE /\ UNCHANGED bob
  \/ bob /\ bob' = FALSE /\ UNCHANGED alice

Exclusive == ~(alice /\ bob)
====
