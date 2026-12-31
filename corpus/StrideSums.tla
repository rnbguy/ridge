---- MODULE StrideSums ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Nat: x = n
Finite == x \in {0, 1, 2, 3, 4, 5, 6, 120, 121, 122}
Next == UNCHANGED x
RECURSIVE Skip(_, _, _), Exact(_, _)
\* @type: (Int, Int, Int) => <<Int, Int, Int>>;
Skip(a, n, b) == IF n <= 1 THEN <<a, n, b>> ELSE Skip(a+2*n-2,n-2,b+1)
Exact(n, a) == IF n = 0 THEN a ELSE Exact(n-3,a+1)
Inv == LET r == Skip(0,x,0)
       IN /\ r[2] \in {0,1}
          /\ 2*r[1]+r[2] = x*x
          /\ 2*r[3]+r[2] = x
          /\ Exact(3*x,7) = x+7
Bad == Skip(0,x,0)[3] < 60
Outside == Exact(3*x+1,7) = x+7
====
