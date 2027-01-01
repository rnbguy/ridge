---- MODULE PowerInline ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Set(Set(Int));
  choices
Init == choices = {s \in SUBSET (1..3) : 2 \notin s}
Next == UNCHANGED choices
Good == Cardinality(choices) = 4 /\ {1,3} \in choices
Bad == Cardinality(choices) = 3
====
