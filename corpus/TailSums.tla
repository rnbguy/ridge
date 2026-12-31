---- MODULE TailSums ----
EXTENDS Integers
VARIABLES
  \* @type: Int;
  x,
  \* @type: Int;
  y
Init == /\ \E i \in Nat: x = i
        /\ \E j \in Int: y = j
Finite == x \in {0, 1, 3, 5, 120} /\ y \in {-4, 7}
Next == UNCHANGED <<x,y>>
RECURSIVE Sum(_, _), Shift(_, _), Both(_, _, _)
Sum(n, a) == IF n = 0 THEN a ELSE Sum(n-1, a + 2*n - 1)
Shift(a, n) == IF n <= 3 THEN a ELSE Shift(n + a, n-1)
Both(n, a, b) == IF n = 0 THEN a-b ELSE Both(n-1,a+n,b+n-1)
Inv == /\ Both(x,y,0) = y+x
       /\ Sum(x,y) = y + x*x
       /\ 2 * Shift(y,x) = 2*y + (IF x <= 3 THEN 0 ELSE x*(x+1)-12)
Bad == Sum(x,y) < y + 14400
====
