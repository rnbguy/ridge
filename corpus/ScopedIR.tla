---- MODULE ScopedIR ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: {n: Int, ready: Bool};
  box
Inc(x) == x + 1
Plus(x, y) == Inc(x) + y
Init == box = [n |-> 0, ready |-> FALSE]
Next == box' = [n |-> IF box.n = 0 THEN Plus(box.n, 0) ELSE box.n, ready |-> TRUE]
Inv == \A x \in {0, 1}: [i \in {0,1} |-> Plus(x,i)][x] = 2*x + 1
Bad == ~box.ready
====
