---- MODULE ScopeRoot ----
VARIABLE
    \* @type: Int;
    n
INSTANCE ScopeMiddle WITH counter <- n
====
