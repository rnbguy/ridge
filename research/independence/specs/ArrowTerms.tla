---- MODULE ArrowTerms ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  x
\* The finite and integer encodings have exactly the same two initial states.
Init == x \in 0..1
SymbolicInit == x \in Int /\ x \in 0..1
Next == UNCHANGED x
D == {i \in {1} : i = x}
FromEq == [D -> {0}] = [D -> {1}]
IntoEq == [{0} -> D] = [{1} -> D]
FromLaw == FromEq <=> (x = 0)
IntoLaw == IntoEq <=> (x = 0)
AliasEq == [{0,x} -> {0,1}] = [{0} -> {0,1}]
AliasLaw == AliasEq <=> (x = 0)
AliasNe == [{0,x} -> {0,1}] # [{0} -> {0,1}]
AliasSize == Cardinality([{0,x} -> {0,1}]) = (IF x = 0 THEN 2 ELSE 4)
GuardedSize == Cardinality([{0} -> D]) = x /\ Cardinality([D -> {0,1}]) = x+1
\* Force actual construction through a filter, independently of direct equality.
Maps == {f \in [{0,x} -> {0,1}] : TRUE}
Keys == /\ \A f \in Maps : DOMAIN f = {0,x}
        /\ ((Maps = [{0} -> {0,1}]) <=> (x = 0))
====
