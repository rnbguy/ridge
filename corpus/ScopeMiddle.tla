---- MODULE ScopeMiddle ----
EXTENDS Naturals
VARIABLE counter
A == INSTANCE ScopeLeaf WITH x <- counter, Limit <- 2
B == INSTANCE ScopeLeaf WITH x <- counter, Limit <- 5
Init == A!Init
Next == A!Next
AtFive == B!Init
BeforeFive == ~AtFive
====
