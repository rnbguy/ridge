---- MODULE ProductIndex ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int: n >= 0 /\ n <= 1 /\ x = n
Finite == x \in 0..1
Next == x' = 1 - x
\* @type: Set(<<Int, Int>>);
Keys == {<<0, 0>>, <<0, 1>>, <<1, 0>>, <<1, 1>>}
Table == [k \in Keys |-> [val |-> 10*k[1] + k[2]]]
Updated == [Table EXCEPT ![<<x, 1>>] = [val |-> 42]]
Inv == /\ Table[<<x, 0>>].val = 10*x
       /\ Updated[<<x, 1>>].val = 42
       /\ Updated[<<1-x, 1>>].val = 10*(1-x) + 1
Bad == Table[<<x, 0>>].val = 0
====
