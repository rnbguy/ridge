---- MODULE MapWrong ----
EXTENDS Integers, Folds
VARIABLE
  \* @type: Int;
  x
Init == x = 0
Next == x' = (x+1) % 4
Min(S) == CHOOSE i \in S : \A j \in S : i <= j
Shift(i) == i = x
Digit(i, tail) == i + 10*tail
Value == MapThenFoldSet(Digit,0,Shift,Min,{3,1,2})
Inv == Value = 321+111*x /\ MapThenFoldSet(Digit,x,Shift,Min,{}) = x
Bad == Value < 500
====
