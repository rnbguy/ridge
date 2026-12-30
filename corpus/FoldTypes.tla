---- MODULE FoldTypes ----
EXTENDS Integers
Fold(op(_,_), items, base) ==
    LET f[s \in SUBSET items] ==
            IF s = {} THEN base
            ELSE LET a == CHOOSE i \in s: TRUE
                 IN op(a, f[s \ {a}])
    IN f[items]
Count(item, acc) == IF item THEN acc+1 ELSE acc
All(item, acc) == (item > 0) /\ acc
First == Fold(Count, {TRUE,FALSE}, 0)
Second == Fold(All, {1,2}, TRUE)
====
