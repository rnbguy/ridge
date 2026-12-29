---- MODULE Flip ----
VARIABLE
  \* @type: Bool;
  bit
Init == bit = FALSE
Next == bit' = ~bit
Inv == bit = FALSE
====
