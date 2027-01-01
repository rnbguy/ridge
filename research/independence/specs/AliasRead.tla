---- MODULE AliasRead ----
EXTENDS Integers
VARIABLES
  \* @type: Int;
  k,
  \* @type: Int -> Int;
  m
Init == k \in 1..2 /\ m \in [{1,k} -> {4,5}] /\ \A i \in DOMAIN m : m[i] = 4
Next == UNCHANGED <<k,m>>
Good == ~(\E j \in DOMAIN m : m[j] /= 4)
Bad == k = 2
====
