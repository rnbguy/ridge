module dedup {
  // One request, at most one retry.
  var wire: str
  var retried: bool
  var charges: int

  action init = all {
    wire' = "request",
    retried' = false,
    charges' = 0,
  }
  action receive = all {
    wire == "request",
    wire' = "reply",
    charges' = if (charges == 0) 1 else charges,
    retried' = retried,
  }
  action loseReply = all {
    wire == "reply", not(retried),
    wire' = "request", retried' = true,
    charges' = charges,
  }
  action finish = all {
    wire == "reply" or wire == "done",
    wire' = "done",
    charges' = charges, retried' = retried,
  }
  action step = any { receive, loseReply, finish }
  val atMostOnce = charges <= 1
}
