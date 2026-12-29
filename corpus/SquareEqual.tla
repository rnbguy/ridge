---- MODULE SquareEqual ----
EXTENDS Integers
VARIABLE
  \* @type: Int -> Int;
  f
Init == f = [i \in Int |-> i * i]
Next == UNCHANGED f
Inv == f = [j \in Int |-> (j+1)*j-j] /\ f = [f EXCEPT ![3] = 9]
Bad == f = [f EXCEPT ![3] = 10]
====
