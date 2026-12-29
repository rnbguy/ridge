module roundrobin {
  // Three workers share one processor.
  var turn: int

  action init = turn' = 0
  action step =
    turn' = if (turn < 2) turn + 1 else 0

  val validTurn = turn.in(0.to(2))

  // If 0 and 1 keep getting turns, so must 2.
  temporal fairTurns =
    (always(eventually(turn == 0)) and
     always(eventually(turn == 1)))
      .implies(always(eventually(turn == 2)))
}
