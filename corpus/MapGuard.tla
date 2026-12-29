---- MODULE MapGuard ----
EXTENDS Integers, Folds
VARIABLE
  \* @type: Int;
  x
Init == \E n \in Int : x = n
Next == UNCHANGED x
Min(S) == CHOOSE i \in S : \A j \in S : i <= j
Id(i) == i
Digit(i, tail) == i + 10*tail
Value == MapThenFoldSet(Digit,0,Id,Min,{i \in 1..3 : i <= x})
Inv == Value = (IF x < 1 THEN 0 ELSE IF x = 1 THEN 1 ELSE IF x = 2 THEN 21 ELSE 321)
Bad == Value # 321
====
