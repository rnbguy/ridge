import {
  parsePhase1fromText,
  parsePhase3importAndNameResolution,
  parsePhase4toposort,
} from "@informalsystems/quint/dist/src/parsing/quintParserFrontend.js"
import { newIdGenerator } from "@informalsystems/quint/dist/src/idGenerator.js"
import { analyzeModules } from "@informalsystems/quint/dist/src/quintAnalyzer.js"
export function parse(src: string) {
  const p = parsePhase1fromText(newIdGenerator(), src, "input.qnt")
  if (p.errors.length) throw Error(p.errors.map((e) => e.message).join("\n"))
  if (
    p.modules.length !== 1 ||
    p.modules[0].declarations.some((d) =>
      ["import", "instance", "export"].includes(d.kind),
    )
  )
    throw Error("Use one self-contained module.")
  const a = parsePhase4toposort(parsePhase3importAndNameResolution(p))
  if (a.errors.length) throw Error(a.errors.map((e) => e.message).join("\n"))
  const [errors, analysis] = analyzeModules(a.table, a.modules)
  if (errors.length) throw Error(errors.map((e) => e.message).join("\n"))
  return {
    name: a.modules[0].name,
    declarations: a.modules[0].declarations,
    types: Object.fromEntries(
      [...analysis.types].map(([id, t]) => [String(id), t.type]),
    ),
    refs: Object.fromEntries(
      [...a.table].map(([id, d]) => [String(id), String(d.id)]),
    ),
  }
}
