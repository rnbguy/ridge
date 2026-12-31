---- MODULE RelationConcat ----
EXTENDS Integers, Sequences
VARIABLES
  \* @type: Seq(Int);
  q,
  \* @type: Seq(Int);
  r
Init == q \in Seq(Int) /\ r = q
Finite == q \in {<<>>, <<1>>, <<-2,4>>} /\ r = q
Next == IF Len(q) < 3
        THEN /\ r' = q \o <<7>>
             /\ q' = Append(r,7)
        ELSE UNCHANGED <<q,r>>
Inv == /\ q = r
       /\ Len(q \o r) = 2*Len(q)
       /\ <<>> \o q = q
       /\ [Append(q,0) EXCEPT ![Len(q)+1] = 7] = q \o <<7>>
       /\ (IF Len(q) = 0 THEN q ELSE r) = q
       /\ \A i \in DOMAIN Append(q,7): Append(q,7)[i] = (q \o <<7>>)[i]
Bad == Len(q) < 3
====
