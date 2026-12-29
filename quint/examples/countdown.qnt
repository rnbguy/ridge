module countdown {
  var seconds: int

  action init = seconds' = 3

  // Does the timer stop at zero?
  action step =
    seconds' = if (seconds >= 0)
      seconds - 1
    else 3

  val nonnegative = seconds >= 0
}
