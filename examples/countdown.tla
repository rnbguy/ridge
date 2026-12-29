---- MODULE countdown ----
EXTENDS Integers

VARIABLE
  \* @type: Int;
  seconds

Init == seconds = 3

\* Does the timer stop at zero?
Next ==
  IF seconds >= 0
  THEN seconds' = seconds - 1
  ELSE seconds' = 3

Nonnegative == seconds >= 0
====
