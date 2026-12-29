---- MODULE RaftElection ----
EXTENDS Integers, FiniteSets
\* One term, equal logs. A grant is the complete request-response pair.
Servers == 1..5
Threshold == 3
VARIABLES
  \* @type: Int -> Int;
  vote,
  \* @type: Set(Int);
  leaders

Init == /\ vote = [i \in Servers |-> 0]
        /\ leaders = {}

Grant(i,c) == /\ vote[i] = 0
              /\ vote' = [vote EXCEPT ![i] = c]
              /\ UNCHANGED leaders

Elect(c) == /\ Cardinality({i \in Servers : vote[i] = c}) >= Threshold
            /\ leaders' = leaders \cup {c}
            /\ UNCHANGED vote

Next == \/ \E i \in Servers : \E c \in Servers : Grant(i,c)
        \/ \E c \in Servers : Elect(c)

ElectionSafety == Cardinality(leaders) <= 1
NoLeader == leaders = {}
====
