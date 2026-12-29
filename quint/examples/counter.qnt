module tlcCounter {
  var counter: int
  action init = counter' = 0
  action step = counter' = if (counter < 3) counter + 1 else 0
  val inv = counter >= 0 and counter <= 3
}
