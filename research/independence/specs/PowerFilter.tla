---- MODULE PowerFilter ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Set(Set(Int));
  choices
Init == LET candidates == SUBSET (1..3)
        IN choices = {s \in candidates : 2 \notin s}
Next == UNCHANGED choices
Good == Cardinality(choices) = 4 /\ {1,3} \in choices
Bad == Cardinality(choices) = 3
====
