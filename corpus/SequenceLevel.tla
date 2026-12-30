---- MODULE SequenceLevel ----
EXTENDS Integers, Sequences
VARIABLE
  \* @type: Seq(Int);
  q
Init == q = <<1,2>>
Next == UNCHANGED q
Never == q' \notin Seq(Int)
FalseAct == q' # q
====
