module choice {
  var x: int

  action init = x' = 0

  action step = {
    nondet y = Set(0, 1, 2, 3, 4).oneOf()
    x' = y
  }

  // Change 4 to 3 to find a counterexample.
  val safe = x <= 4
}