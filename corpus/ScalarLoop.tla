---- MODULE ScalarLoop ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x' = IF x = 2 THEN 1 ELSE x+1
Spec == Init /\ [][Next]_x /\ WF_x(Next)
Reach == <>(x = 2)
Miss == <>(x = 3)
====
