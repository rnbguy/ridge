---- MODULE ArrayRows ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
\* @type: Int -> { a: Int, b: Seq(Int) };
Table == [i \in 0..3 |-> [a |-> i, b |-> <<i+1, i+2>>]]
Changed == [Table EXCEPT ![x] = [a |-> 9, b |-> <<8,7>>]]
Inv == x \in 0..3 => (Table[x].b[2] = x+2 /\ Changed[x].a = 9 /\ Changed[x].b[1] = 8)
Bad == x \in 0..3 => Table[x].a # 2
Unsafe == Table[x].a = x
====
