// A simple counter spec for testing TLC verification
// Can the counter reach 3?
module tlcCounter {
  var counter: int

  action init = counter' = 0

  action step = all {
    counter < 3,
    counter' = counter + 1
    }

  val inv = counter < 3
}
