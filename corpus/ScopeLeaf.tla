---- MODULE ScopeLeaf ----
EXTENDS Naturals
CONSTANT Limit
VARIABLE x
Init == x = Limit
Next == x' = x + 1
PrivateTest == x = 99
====
