---- MODULE Curried ----
EXTENDS Integers, FiniteSets
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
F == [i \in Int |-> [j \in Int |-> i*j+x]]
G == [j \in Int |-> [i \in Int |-> x+j*i]]
H == [i \in Int |-> [j \in Int |-> i*j+i]]
Inv == F = G /\ F /= H /\ F[x][2] = 3*x /\ F \in [Int -> [Int -> Int]]
Bad == F = H
====
