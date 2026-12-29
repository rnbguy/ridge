import { icon } from "./icons.js"

type RecordValue = Record<string, unknown>
function record(v: unknown): v is RecordValue {
  return !!v && typeof v === "object" && !Array.isArray(v)
}

function display(x: unknown): string {
  if (Array.isArray(x)) return "⟨" + x.map(display).join(", ") + "⟩"
  if (!record(x)) return JSON.stringify(x)
  if (Array.isArray(x["#ridgeLambda"])) {
    const [, domain, body, formal, ...writes] = x["#ridgeLambda"] as unknown[]
    const expr = (node: unknown): string => {
      if (!record(node) || !Array.isArray(node["#ridgeExpr"]))
        return display(node)
      const [op, name, ...args] = node["#ridgeExpr"] as unknown[]
      if (op === "ExprBound") return name === formal ? "i" : String(name)
      const infix: Record<string, string> = {
        MULT: "×",
        PLUS: "+",
        MINUS: "−",
        EQ: "=",
        NE: "≠",
        GT: ">",
        GE: "≥",
        LT: "<",
        LE: "≤",
        AND: "∧",
        OR: "∨",
      }
      const label = String(op).slice(4)
      const children = args.map(expr)
      if (label === "IF")
        return `IF ${children[0]} THEN ${children[1]} ELSE ${children[2]}`
      return infix[label]
        ? "(" + children.join(" " + infix[label] + " ") + ")"
        : label + "(" + children.join(", ") + ")"
    }
    let text = `[i ∈ ${String(domain)} ↦ ${expr(body)}]`
    for (let j = 0; j < writes.length; j += 2)
      text = `[${text} EXCEPT ![${display(writes[j])}] = ${display(writes[j + 1])}]`
    return text
  }
  if ("#bigint" in x) return String(x["#bigint"])
  if (Array.isArray(x["#set"]))
    return "{" + x["#set"].map(display).join(", ") + "}"
  if (Array.isArray(x["#tup"])) return display(x["#tup"])
  if (Array.isArray(x["#map"]))
    return (
      "[" +
      x["#map"]
        .map((p) =>
          Array.isArray(p) ? p.map(display).join(" ↦ ") : display(p),
        )
        .join(", ") +
      "]"
    )
  return (
    "[" +
    Object.entries(x)
      .map(([k, v]) => k + " ↦ " + display(v))
      .join(", ") +
    "]"
  )
}

export function renderTrace(
  states: unknown[],
  target: HTMLElement,
  temporal = false,
) {
  target.replaceChildren()
  const fragment = document.createDocumentFragment()
  states.forEach((state, i) => {
    if (!record(state)) return
    const row = document.createElement("details")
    row.className = "cds--accordion__item"
    const fields = Object.entries(state).filter(([k]) => k !== "#meta")
    row.open =
      (!matchMedia("(max-width:760px)").matches &&
        states.length <= 6 &&
        fields.length <= 2) ||
      i === states.length - 1
    const summary = document.createElement("summary")
    summary.textContent = "State " + i
    if (temporal && i === states.length - 1) {
      const repeat = states.findIndex(
        (other) =>
          record(other) &&
          fields.every(
            ([key, value]) =>
              JSON.stringify(other[key]) === JSON.stringify(value),
          ),
      )
      if (repeat >= 0 && repeat < i) {
        summary.textContent = "State " + i + " · repeats state " + repeat
        summary.classList.add("loop")
      }
    }
    if (i === states.length - 1) {
      const badge = document.createElement("span")
      badge.className = "cds--tag cds--tag--red cds--tag--sm"
      badge.textContent = summary.classList.contains("loop")
        ? "Loop"
        : "Violation"
      summary.append(badge)
    }
    const preview = document.createElement("span")
    preview.className = "preview"
    const prev = states[i - 1]
    preview.textContent = fields
      .filter(
        ([k, v]) =>
          !record(prev) || JSON.stringify(prev[k]) !== JSON.stringify(v),
      )
      .map(([k, v]) => k + " = " + display(v))
      .join(" · ")
      .slice(0, 120)
    summary.append(preview, icon("chevron-down"))
    row.append(summary)
    for (const [k, v] of fields) {
      const field = document.createElement("div"),
        key = document.createElement("b")
      field.className = "value"
      key.textContent = k
      field.append(key, " = " + display(v))
      row.append(field)
    }
    fragment.append(row)
  })
  target.append(fragment)
}
