---- MODULE FoldSeed ----
EXTENDS Integers
Fold(op(_, _), items, seed) ==
  LET loop[rest \in SUBSET items] ==
        IF rest = {} THEN seed
        ELSE LET x == CHOOSE t \in rest : TRUE
             IN op(x, loop[rest \ {x}])
  IN loop[items]
Plus(x, y) == x + y
Value == Fold(Plus, {1, 2}, FALSE)
====
