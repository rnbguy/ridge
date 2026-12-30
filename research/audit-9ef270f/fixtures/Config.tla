---- MODULE Config ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x \in 0..1
Keep == x = 1
Next == x' = x
Last == x' = 0
SpecA == Keep /\ Init /\ [][Next]_x
SpecB == Init /\ Keep /\ [][Next]_x
SpecC == Keep /\ [][Next]_x /\ [][Last]_x
SpecD == Keep /\ [][Last]_x /\ [][Next]_x
Good == x = 1
Bad == x = 0
Never == [] (x = 1)
====
