---- MODULE LengthControl ----
EXTENDS OrderedLength
Available == ~ENABLED (q' \in {<<>>,<<0>>,<<1,2>>} /\ Len(q') < 0 /\ UNCHANGED n)
====
