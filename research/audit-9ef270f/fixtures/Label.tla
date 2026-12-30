---- MODULE Label ----
EXTENDS Integers
VARIABLE
  \* @type: {tag: Str, value: Int};
  r
Init == r = [tag |-> "key", value |-> 0]
Next == UNCHANGED r
Inv == r.value # 0
====
