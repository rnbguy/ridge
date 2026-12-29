---- MODULE RaftSchedule ----
EXTENDS raft
\* Pin a nine-transition election to legal upstream steps.
VARIABLE
    \* @type: Int;
    depth
Start == Init /\ depth = 0
Schedule ==
   CASE depth = 0 -> Timeout(1)
     [] depth = 1 -> RequestVote(1,1)
     [] depth = 4 -> RequestVote(1,2)
     [] depth = 8 -> BecomeLeader(1)
     [] OTHER -> \E m \in DOMAIN messages : Receive(m)
Advance == /\ depth < 9
           /\ Next
           /\ Schedule
           /\ depth' = depth + 1
NoLeader == elections = {}
====
