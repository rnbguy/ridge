---- MODULE RaftBound ----
EXTENDS raft
\* Keep the upstream transitions intact. Bound explicit runs too.
VARIABLE
    \* @type: Int;
    depth
Start == Init /\ depth = 0
Advance == Next /\ depth < 4 /\ depth' = depth + 1
ElectionSafety == \A e \in elections : \A f \in elections :
                    e.eterm = f.eterm => e.eleader = f.eleader
====
