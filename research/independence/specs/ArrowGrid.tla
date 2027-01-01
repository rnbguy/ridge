---- MODULE ArrowGrid ----
EXTENDS Integers, FiniteSets
VARIABLES
  \* @type: Set(Int);
  a,
  \* @type: Set(Int);
  b,
  \* @type: Set(Int);
  c,
  \* @type: Set(Int);
  d
S == SUBSET {0,1}
Init == a \in S /\ b \in S /\ c \in S /\ d \in S
\* The hidden key at 0 covers the whole grid. At 1 it aliases the other
\* key and contributes only duplicates of visible assignments.
SymbolicInit ==
    \E k \in Int : /\ k \in 0..1
                   /\ a \in SUBSET {k,1} /\ b \in SUBSET {k,1}
                   /\ c \in SUBSET {k,1} /\ d \in SUBSET {k,1}
Next == UNCHANGED <<a,b,c,d>>
\* @type: () => <<Set(Int), Set(Int), Set(Int), Set(Int)>>;
View == <<a,b,c,d>>
\* Two equal empty spaces, two singleton empty maps, or the same nonempty product.
Expected == IF a = {} \/ c = {} THEN a = c
            ELSE IF b = {} \/ d = {} THEN b = d
            ELSE a = c /\ b = d
Equal == [a -> b] = [c -> d]
Unequal == [a -> b] # [c -> d]
EqLaw == Equal <=> Expected
NeLaw == Unequal <=> ~Expected
====
