---- MODULE ScopeFlat ----
EXTENDS Naturals
VARIABLE
    \* @type: Int;
    n
Init == n = 2
Next == n' = n + 1
BeforeFive == n /= 5
====
