module commit {
  var readyA: bool
  var readyB: bool
  var decision: str

  action init = all {
    readyA' = false, readyB' = false,
    decision' = "open",
  }
  action prepare = all {
    decision == "open",
    decision' = decision,
    any {
      all { readyA' = true, readyB' = readyB },
      all { readyB' = true, readyA' = readyA },
    },
  }
  action decide = all {
    decision == "open",
    readyA' = readyA, readyB' = readyB,
    any {
      decision' = "abort",
      all { readyA, readyB, decision' = "commit" },
    },
  }
  action done = all {
    decision != "open", decision' = decision,
    readyA' = readyA, readyB' = readyB,
  }

  action step = any { prepare, decide, done }
  val agreement = decision != "commit" or (readyA and readyB)
}
