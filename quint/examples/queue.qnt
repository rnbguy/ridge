module queue {
  var used: int
  val capacity = 3

  action init = used' = 0
  action enqueue = all {
    used <= capacity, used' = used + 1
  }
  action dequeue = all {
    used > 0, used' = used - 1
  }
  action step = any { enqueue, dequeue }

  val fits = used <= capacity
}
