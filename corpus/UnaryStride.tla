---- MODULE UnaryStride ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x \in Nat
Finite == x \in {0, 1, 2, 3, 5, 6, 121, 122}
Next == UNCHANGED x
RECURSIVE Sum(_), Exact(_)
Sum(n) == IF n <= 0 THEN 7 ELSE n + Sum(n-3)
Exact(n) == IF n = 0 THEN 11 ELSE Exact(n-2) + n*n
Walk[n \in Nat] == IF n <= 2 THEN 0 ELSE Walk[n-3]+1
Inv == /\ 2*(Sum(3*x)-7) = 3*x*(x+1)
       /\ 3*(Exact(2*x)-11) = 2*x*(x+1)*(2*x+1)
       /\ Walk[x] = x \div 3
Bad == Sum(x) < 2000
Outside == Exact(2*x+1) >= 11
====
