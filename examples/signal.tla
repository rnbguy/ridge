---- MODULE signal ----
VARIABLE
  \* @type: Str;
  light

Init == light = "red"

Next ==
  \/ light = "red"    /\ light' = "green"
  \/ light = "green"  /\ light' = "yellow"
  \/ light = "yellow" /\ light' = "red"

ValidColor == light \in {"red", "green", "yellow"}
====
