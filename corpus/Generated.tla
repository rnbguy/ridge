---- MODULE Generated ----
EXTENDS Integers, Apalache
VARIABLE
    \* @type: Int -> Int;
    f
Init == f = Gen(4)
Next == UNCHANGED f
Empty == DOMAIN f = {}
NonEmpty == DOMAIN f /= {}
====
