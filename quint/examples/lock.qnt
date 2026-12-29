module mutex {
  var alice: bool
  var bob: bool

  action init = all {
    alice' = false, bob' = false
  }

  // Enter only if the other process is out.
  action step = any {
    all { not(bob), alice' = true, bob' = bob },
    all { not(alice), bob' = true, alice' = alice },
    all { alice, alice' = false, bob' = bob },
    all { bob, bob' = false, alice' = alice }
  }

  val safe = not(alice and bob)
}