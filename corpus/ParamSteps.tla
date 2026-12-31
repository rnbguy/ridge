---- MODULE ParamSteps ----
EXTENDS Integers
VARIABLES
  \* @type: Int;
  x,
  \* @type: Int;
  k
Init == x \in Nat /\ k \in Nat /\ k > 0
Finite == x \in {0, 1, 2, 3, 5, 6, 121, 122} /\ k \in {1, 2, 3, 7}
Next == UNCHANGED <<x,k>>
RECURSIVE Count(_,_,_,_)
\* @type: (Int, Int, Int, Int) => <<Int, Int, Int>>;
Count(a,n,s,b) == IF n <= 0 THEN <<a,n,b>> ELSE Count(a+1,n-s,s,b+n)
Inv == LET r == Count(0,x,k,0)
       IN /\ r[2] <= 0 /\ r[2] > -k
          /\ r[1]*k+r[2] = x
          /\ 2*r[3] = r[1]*(x+r[2]+k)
Bad == Count(0,x,k,0)[1] < 120
Outside == Count(0,x,k-1,0)[1] >= 0
====
