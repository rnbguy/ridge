---- MODULE EmptyArrow ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == UNCHANGED x
D == {i \in 1..3 : i < x}
FromEmpty == [D -> {1}] = [D -> {2,3}]
IntoEmpty == [{1} -> D] = [{2,3} -> D]
Different == [D -> D] # [D -> {2,3}]
Nonempty == [{1} -> D] # [{2,3} -> D]
Size == Cardinality([D -> {1}]) = 1 /\ Cardinality([{2,3} -> D]) = 0
====
