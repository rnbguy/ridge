---- MODULE lock ----
VARIABLES
  \* @type: Bool;
  alice,
  \* @type: Bool;
  bob

Init == alice = FALSE /\ bob = FALSE

\* Enter only if the other process is out.
Next ==
  \/ ~bob /\ alice' = TRUE /\ UNCHANGED bob
  \/ ~alice /\ bob' = TRUE /\ UNCHANGED alice
  \/ alice /\ alice' = FALSE /\ UNCHANGED bob
  \/ bob /\ bob' = FALSE /\ UNCHANGED alice

Exclusive == ~(alice /\ bob)
====
