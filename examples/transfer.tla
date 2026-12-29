---- MODULE transfer ----
EXTENDS Naturals

VARIABLES
  \* @type: Int;
  wallet,
  \* @type: Int;
  vault

Init == wallet = 4 /\ vault = 0

Deposit ==
  /\ wallet > 0
  /\ wallet' = wallet - 1
  /\ vault' = vault + 1

Withdraw ==
  /\ vault > 0
  /\ vault' = vault - 1
  /\ wallet' = wallet + 1

Next == Deposit \/ Withdraw
Conserved == wallet + vault = 4
====
