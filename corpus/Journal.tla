---- MODULE Journal ----
EXTENDS Naturals, Sequences
VARIABLES
  \* @type: Int;
  ticket,
  \* @type: Seq({key: Int, checksum: Int});
  entries
Init == /\ ticket \in 1..33
        /\ entries = <<>>
Next == /\ Len(entries) < 2
        /\ entries' = Append(entries, [key |-> ticket, checksum |-> 2 * ticket])
        /\ ticket' = ticket
Consistent == Len(entries) = 0 \/ Head(entries).checksum = 2 * Head(entries).key
Empty == Len(entries) = 0
====
