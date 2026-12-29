module signal {
  var light: str

  action init = light' = "red"
  action step = any {
    all { light == "red", light' = "green" },
    all { light == "green", light' = "yellow" },
    all { light == "yellow", light' = "red" },
  }

  val validColor = light.in(Set("red", "green", "yellow"))
}
