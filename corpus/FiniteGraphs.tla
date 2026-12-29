---- MODULE FiniteGraphs ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int -> Int;
  f
D == 0..2
Init == f \in [D -> D]
Next == UNCHANGED f
\* @type: (Int -> Int) => (Int -> Int);
Rotate(g) == [i \in D |-> g[(i+1) % 3]]
Twice(Op(_), g) == Op(Op(g))
Orbit == {f, Rotate(f), Twice(Rotate, f)}
Constant == f[0] = f[1] /\ f[1] = f[2]
Inv == /\ Rotate(Twice(Rotate, f)) = f
       /\ Cardinality(Orbit) = (IF Constant THEN 1 ELSE 3)
       /\ \A g \in Orbit : {g[i] : i \in D} = {f[i] : i \in D}
Bad == Cardinality(Orbit) = 3
====
