---- MODULE InferLegacy ----
EXTENDS Naturals
VARIABLE state
Init == state = [tag |-> "idle"]
Next == state' = [tag |-> "sent", height |-> 1]
Safe == state.tag = "idle"
====
