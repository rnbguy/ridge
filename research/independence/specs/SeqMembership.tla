---- MODULE SeqMembership ----
EXTENDS Integers, Sequences
VARIABLE
  \* @type: Seq(Int);
  s
Init == s = <<1,2>>
Next == UNCHANGED s
Good == s \in Seq(1..2)
Bad == s \in Seq({1})
====
