---- MODULE SharedBindings ----
EXTENDS Integers
VARIABLE
  \* @type: Int;
  x
Allowed == \E n \in Nat: x = n
Init == Allowed /\ x = 1
Swapped == x = 1 /\ Allowed
RepeatDomain == Allowed /\ Allowed /\ x <= 1
Direct == x \in Nat /\ x \in Int /\ x = 1
Nested == \E i \in Nat: x = i /\ x = 1
Alternative == (Allowed /\ x = 1) \/ (Allowed /\ x = 0)
Contradiction == Allowed /\ x = -1
Pick == \E n \in Nat: x' = n
Next == Pick /\ x' = 2
Reverse == x' = 2 /\ Pick
Hold == Pick /\ UNCHANGED x
DirectStep == x' \in Nat /\ x' = 2
RECURSIVE Count(_, _)
Count(a, n) == IF n = 0 THEN a ELSE Count(a+1,n-1)
Inv == Count(0,x) = x
Bad == Count(0,x) < 2
First == Count(0,x) # 1
Nonzero == Count(0,x) # 0
====
