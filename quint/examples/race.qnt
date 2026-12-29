module mutex {
  var alice: bool
  var bob: bool

  action init = all {
    alice' = false, bob' = false
  }

  // Bug: Alice ignores Bob. Can both enter?
  action step = any {
    all { alice' = true, bob' = bob },
    all { not(alice), bob' = true, alice' = alice },
    all { alice, alice' = false, bob' = bob },
    all { bob, bob' = false, alice' = alice }
  }

  val safe = not(alice and bob)
}