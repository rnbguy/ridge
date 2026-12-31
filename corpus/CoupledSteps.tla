---- MODULE CoupledSteps ----
EXTENDS Integers
VARIABLES
  \* @type: Int;
  x,
  \* @type: Int;
  y
Init == x \in Nat /\ y \in Int
Finite == x \in {0, 1, 2, 3, 5, 120, 121} /\ y \in {-4, 7}
Next == UNCHANGED <<x,y>>
RECURSIVE Powers(_,_,_,_), Cross(_,_,_), Swap(_,_,_), Jump(_,_,_)
\* @type: (Int, Int, Int, Int) => <<Int, Int, Int>>;
Powers(a,n,b,c) == IF n = 0 THEN <<a,b,c>>
                    ELSE Powers(a+1,n-1,b+2*a+1,c+3*b+3*a+1)
\* @type: (Int, Int, Int) => <<Int, Int>>;
Cross(n,a,b) == IF n = 0 THEN <<a,b>> ELSE Cross(n-1,2*a-b+n,a)
Swap(n,a,b) == IF n <= 0 THEN a ELSE Swap(n-1,b+1,a+1)
Jump(n,a,b) == IF n = 0 THEN b ELSE Jump(n-2,a+1,b+a)
Inv == LET r == Powers(0,x,0,y)
           s == Cross(x,y,y)
       IN /\ r[1] = x /\ r[2] = x*x /\ r[3] = y+x*x*x
          /\ 2*(s[1]-s[2]) = x*(x+1)
          /\ 3*(s[2]-y) = (x-1)*x*(x+1)
          /\ Swap(x,y,y+1) = y+x+(x % 2)
          /\ 2*Jump(2*x,0,y) = 2*y+x*(x-1)
Bad == Powers(0,x,0,y)[3] < y+1728000
Outside == Jump(2*x+1,0,y) >= y
====
