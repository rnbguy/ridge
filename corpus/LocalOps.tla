---- MODULE LocalOps ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
ApplyTwice(op(_), n) == op(op(n))
Offset(a, n) ==
  LET Add(y) == y + a
      Inc(z) == ApplyTwice(Add, z)
  IN Inc(n)
Init == x = 0
Next == x' = IF x < 6 THEN Offset(1,x) ELSE x
Inv == x % 2 = 0 /\ x <= 6
Bad == x < 4
====
