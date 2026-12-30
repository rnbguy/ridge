---- MODULE PackageOption ----
EXTENDS Integers, Option
VARIABLE
  \* @type: Int;
  x
Init == x = 1
Next == UNCHANGED x
Inv == IsSome(Some(x))
====
