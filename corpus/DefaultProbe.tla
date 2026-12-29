---- MODULE DefaultProbe ----
EXTENDS Integers
VARIABLE
  \* @type: Int -> Int;
  f
Init == f = [[i \in Int |-> 7] EXCEPT ![3] = 1]
Next == UNCHANGED f
AtWrite == f[3] = 1
AtOther == f[2] = 7
ZeroWrite == f[3] = 0
ZeroOther == f[2] = 0
====
