---- MODULE Exchange ----
EXTENDS Integers
VARIABLES a, b, n, ok
Swap == INSTANCE Selection WITH a <- b, b <- a
Init == a = 3 /\ b = 2 /\ n = 0 /\ ok = TRUE
Next == n < 400 /\ n' = n+1 /\ UNCHANGED <<a,b>>
        /\ ok' = Swap!Keeps(2, IF n < 300 THEN 2 ELSE 3)
Inv == ok
====
