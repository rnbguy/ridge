module transfer {
  var wallet: int
  var vault: int

  action init = all { wallet' = 4, vault' = 0 }

  action deposit = all {
    wallet > 0,
    wallet' = wallet - 1,
    vault' = vault + 1,
  }
  action withdraw = all {
    vault > 0,
    vault' = vault - 1,
    wallet' = wallet + 1,
  }

  action step = any { deposit, withdraw }
  val conserved = wallet + vault == 4
}
