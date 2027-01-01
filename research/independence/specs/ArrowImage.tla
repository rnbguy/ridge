---- MODULE ArrowImage ----
EXTENDS Integers, FiniteSets
VARIABLES
  \* @type: Int;
  x,
  \* @type: Int -> Int;
  f
D == {i \in {1} : i = x}
\* Both initializers describe the empty map and the two maps from {1}.
Init == x \in 0..1 /\ f \in [D -> {0,1}]
SymbolicInit == /\ x \in Int /\ x \in 0..1
                /\ f \in [D -> Int]
                /\ \A i \in D : f[i] \in 0..1
Next == UNCHANGED <<x,f>>
Domain == DOMAIN f = D /\ Cardinality(DOMAIN f) = x
Nonempty == DOMAIN f # {}
Zero == \A i \in D : f[i] = 0
\* @type: () => <<Int, Int -> Int>>;
View == <<x,f>>
\* @type: () => <<Int>>;
Keys == <<x>>
Never == x = 2
====
