import { makeLink, decodeLink } from "./share.js"
import "@carbon/styles/css/styles.css"
import "@fontsource/ibm-plex-sans/latin-400.css"
import "@fontsource/ibm-plex-sans/latin-600.css"
import "@fontsource/ibm-plex-mono/latin-400.css"
import "@fontsource/ibm-plex-mono/latin-600.css"
import "./theme.js"
import { controls } from "./controls.js"
import { createEditor } from "./editor.js"
import { icon } from "./icons.js"
import { renderTrace } from "./trace.js"
import type {
  Backend,
  Language,
  ResponseData,
  CheckRequest,
} from "./protocol.js"

function el<T extends HTMLElement = HTMLElement>(id: string): T {
  const node = document.getElementById(id)
  if (!node) throw Error("Missing " + id)
  return node as T
}
const button = (id: string) => el<HTMLButtonElement>(id)
const select = (id: string) => el<HTMLSelectElement>(id)
const input = (id: string) => el<HTMLInputElement>(id)
const language = select("language"),
  backend = select("backend"),
  example = select("example"),
  mode = select("kind")
const bound = input("bound"),
  property = input("prop"),
  form = el<HTMLFormElement>("options")
const moduleLabel = el("module"),
  result = el("result"),
  trace = el("trace")
const run = button("run"),
  stop = button("stop"),
  json = button("json"),
  copy = button("copy"),
  generated = button("generated")
const exitFocus = controls()
interface Draft {
  source: string
  property: string
  mode: string
  bound: string
}
const drafts = new Map<string, Draft>()
let current = "",
  original = "",
  version = 0,
  active: Worker | undefined,
  generatedSource = "",
  started = 0
let timeout: number | undefined
const previewPane = el("preview"),
  resultsPane = el("resultsPane"),
  resultsTab = button("resultsTab")
const viewer = createEditor(
  previewPane,
  () => {},
  () => {},
  () => {},
  true,
)
function selectPane(show: boolean) {
  previewPane.hidden = !show
  resultsPane.hidden = show
  resultsTab.setAttribute("aria-selected", String(!show))
  generated.setAttribute("aria-selected", String(show))
  generated.tabIndex = show ? 0 : -1
  resultsTab.tabIndex = show ? -1 : 0
  json.hidden = show || !trace.childElementCount
  el("elapsed").hidden = show
  copy.title = show ? "Copy generated TLA+" : "Copy output"
  copy.setAttribute("aria-label", copy.title)
  if (show) {
    if (viewer.text() !== generatedSource) viewer.load(generatedSource, "tla")
    viewer.measure()
  }
}
resultsTab.onclick = () => selectPane(false)
el("outputTabs").onkeydown = (e) => {
  if (!["ArrowRight", "ArrowLeft", "Home", "End"].includes(e.key)) return
  e.preventDefault()
  const target =
    e.key === "Home"
      ? resultsTab
      : e.key === "End"
        ? generated
        : e.target === generated
          ? resultsTab
          : generated
  target.focus()
}
const cursor = (line: number, col: number) =>
  (el("position").textContent = "Ln " + line + ", Col " + col)
const editor = createEditor(
  el("src"),
  () => {
    changed()
    modified()
  },
  cursor,
  () => {
    if (!active && !run.disabled) form.requestSubmit()
  },
)
function dirty() {
  return editor.text() !== original
}
function modified() {
  if (current) {
    if (dirty()) editedFiles.add(current)
    else editedFiles.delete(current)
  }
  el("lesson").hidden = dirty()
  button("reset").disabled = !dirty()
  el("edited").hidden = !dirty()
}
function saveDraft() {
  if (current)
    drafts.set(current, {
      source: editor.text(),
      property: property.value,
      mode: mode.value,
      bound: bound.value,
    })
}
function status(title: string, state = "idle", symbol = "info") {
  el("status").textContent = title
  el("report").dataset.state = state
  const kind = state === "bad" ? "error" : state === "ok" ? "success" : "info"
  el("report").className =
    "cds--inline-notification cds--inline-notification--low-contrast cds--inline-notification--" +
    kind
  el("symbol").replaceChildren(icon(symbol))
}
function end() {
  window.clearTimeout(timeout)
  active?.terminate()
  active = undefined
  run.hidden = false
  stop.hidden = true
  generated.disabled = false
}
function clear() {
  end()
  el("elapsed").textContent = ""
  trace.hidden = true
  trace.replaceChildren()
  result.hidden = false
  result.textContent = ""
  copy.disabled = true
  json.hidden = true
  json.textContent = "JSON"
  json.setAttribute("aria-pressed", "false")
  el("scroll").scrollTop = 0
  generatedSource = ""
  selectPane(false)
}
function changed() {
  el("scope").textContent =
    backend.value === "stla"
      ? mode.value === "temporal"
        ? "sTLA+ explores the finite graph with stuttering. Deadlock checks are off."
        : "sTLA+ explores the finite graph. Deadlock checks are off."
      : mode.value === "temporal"
        ? "Ridge checks bounded loops over Next. Stuttering requires a matching transition."
        : "Ridge checks bounded paths and reports deadlocks when no path can continue."
  clear()
  status("Ready")
  if (mode.value === "temporal") {
    result.textContent =
      backend.value === "ridge"
        ? "Look for a repeating counterexample within the bound."
        : "Explore the finite state graph for a cycle that violates the property."
    return
  }
  result.textContent =
    backend.value === "ridge"
      ? "Check the property up to the selected bound.\n\nCtrl / ⌘ + Enter to run."
      : "Explore the reachable state graph. Use a finite model. You can stop the run at any time."
}
function setMode() {
  const quint = language.value === "quint"
  el("lang").textContent = quint ? "Quint" : "TLA+"
  el("outputTabs").hidden = !quint
  el("resultTitle").hidden = quint
  resultsPane.setAttribute("role", quint ? "tabpanel" : "region")
  resultsPane.setAttribute(
    "aria-labelledby",
    quint ? "resultsTab" : "resultTitle",
  )
  mode.title = "Property type"
  const explicit = backend.value === "stla"
  bound.disabled = explicit
  bound.hidden = explicit
  document.querySelector<HTMLLabelElement>('label[for="bound"]')!.hidden =
    explicit
  backend.title = explicit
    ? "Explicit state exploration with sTLA+ (TLC)"
    : "Bounded symbolic checking with Ridge and Z3"
  changed()
}
async function loadExample(auto = false) {
  saveDraft()
  const seq = ++version,
    lang = language.value as Language
  const option = example.selectedOptions[0]
  const file = option.value + (lang === "tla" ? ".tla" : ".qnt")
  current = ""
  button("share").disabled = true
  clear()
  run.disabled = generated.disabled = true
  status("Loading example…")
  try {
    const response = await fetch("specs/" + file)
    if (!response.ok) throw Error("Could not load " + file)
    const source = await response.text()
    if (seq !== version) return
    current = file
    button("share").disabled = false
    original = source.replace(/\r\n?/g, "\n")
    const draft = drafts.get(current)
    moduleLabel.textContent = file
    property.value = draft?.property ?? option.dataset[lang] ?? ""
    bound.value = draft?.bound ?? "10"
    mode.value = draft?.mode ?? option.dataset.type ?? "inv"
    editor.load(draft?.source ?? original, lang)
    run.disabled = generated.disabled = false
    modified()
    setMode()
    el("lesson").textContent = option.dataset.hint ?? ""
    if (auto) form.requestSubmit()
  } catch (e) {
    if (seq === version) {
      status("Load failed", "bad", "alert")
      result.textContent = String(e)
    }
  }
}
language.onchange = () => void loadExample()
example.onchange = () => void loadExample()
backend.onchange = setMode
mode.onchange = () => {
  const option = example.selectedOptions[0]
  if (option.dataset.type === "temporal") {
    const state = language.value === "quint" ? "validTurn" : "ValidTurn"
    const temporal = option.dataset[language.value]!
    if (property.value === state || property.value === temporal) {
      property.value = mode.value === "inv" ? state : temporal
    }
  }
  changed()
}
property.oninput = bound.oninput = changed
button("reset").onclick = () => {
  if (!dirty() || !confirm("Discard edits to this example?")) return
  editor.load(original, language.value as Language)
  modified()
  changed()
}
button("save").onclick = () => {
  const a = document.createElement("a")
  a.download = current
  a.href = URL.createObjectURL(
    new Blob([editor.text()], { type: "text/plain" }),
  )
  a.click()
  setTimeout(() => URL.revokeObjectURL(a.href), 1000)
}
window.onbeforeunload = (e) => {
  saveDraft()
  if (dirty() || Array.from(drafts.keys()).some((k) => editedFiles.has(k))) {
    e.preventDefault()
    e.returnValue = true
  }
}
const editedFiles = new Set<string>()
json.onclick = () => {
  result.hidden = !result.hidden
  trace.hidden = !result.hidden
  json.textContent = result.hidden ? "JSON" : "Trace"
  json.setAttribute("aria-pressed", String(!result.hidden))
  el("scroll").scrollTop = 0
}
copy.onclick = async () => {
  try {
    await navigator.clipboard.writeText(
      previewPane.hidden ? (result.textContent ?? "") : generatedSource,
    )
    copy.replaceChildren(icon("check"))
    window.setTimeout(() => copy.replaceChildren(icon("copy")), 1600)
  } catch {
    if (!previewPane.hidden) {
      viewer.selectAll()
      return
    }
    result.hidden = false
    trace.hidden = true
    window.getSelection()?.selectAllChildren(result)
  }
}
function cancel(message = "Stopped") {
  clear()
  status(message, "idle", "square-fill")
  result.textContent = "Verification did not finish."
}
stop.onclick = () => cancel()
function check(preview = false) {
  if (!current || active || !form.reportValidity()) return
  clear()
  exitFocus()
  const worker = new Worker("dist/bridge.js")
  active = worker
  run.hidden = true
  stop.hidden = false
  generated.disabled = true
  started = performance.now()
  const message: CheckRequest = {
    source: editor.text(),
    language: language.value as Language,
    backend: backend.value as Backend,
    mode: mode.value as "inv" | "temporal",
    property: property.value.trim(),
    bound: bound.valueAsNumber,
    preview,
  }
  status("Checking locally…", "idle", "clock")
  result.textContent = preview
    ? "Generating typed TLA+…"
    : backend.value === "ridge"
      ? "Loading the local symbolic checker…"
      : "Exploring reachable states. No depth bound applies."
  timeout = window.setTimeout(
    () => cancel("Time limit reached (120 s)"),
    120000,
  )
  function finish() {
    end()
    el("elapsed").textContent = Math.round(performance.now() - started) + " ms"
    copy.disabled = false
  }
  worker.onerror = (e) => {
    if (active !== worker) return
    finish()
    status("Worker error", "bad", "alert")
    result.textContent = e.message
  }
  worker.onmessage = ({ data }: MessageEvent<ResponseData>) => {
    if (active !== worker) return
    if (data.kind === "progress") {
      status(data.message, "idle", "clock")
      return
    }
    if (data.kind === "generated") {
      generatedSource = data.source
      if (preview) {
        finish()
        status("Ready")
        result.textContent = "Run Check to verify this specification."
        el("elapsed").textContent = ""
        selectPane(true)
        generated.focus()
      }
      return
    }
    finish()
    result.textContent = data.text
    if (data.status === "bad") {
      const states = data.states ?? []
      const heading =
        data.summary === "Deadlock"
          ? "Deadlock"
          : data.summary === "Temporal violation"
            ? "Temporal violation"
            : "Violation"
      status(
        heading + (states.length ? " · depth " + (states.length - 1) : ""),
        "bad",
        "x-circle",
      )
      if (states.length) {
        result.textContent = JSON.stringify(states, null, 2)
        result.hidden = true
        trace.hidden = false
        json.hidden = false
        renderTrace(states, trace, message.mode === "temporal")
      }
    } else if (data.status === "issue") {
      status("Inconclusive", "bad", "alert")
    } else
      status(
        message.backend === "ridge"
          ? data.text.split(".")[0]
          : "No violation found",
        "ok",
        "check-circle",
      )
  }
  worker.postMessage(message)
}
form.onsubmit = (e) => {
  e.preventDefault()
  check()
}
generated.onclick = () => {
  if (!generatedSource) {
    check(true)
    return
  }
  exitFocus()
  selectPane(true)
}
const dialog = el<HTMLDialogElement>("sharing"),
  link = input("link"),
  info = el("linkInfo")
button("closeShare").onclick = () => dialog.close()
button("share").onclick = async () => {
  link.value = ""
  button("copyLink").disabled = true
  info.textContent = "Compressing…"
  dialog.showModal()
  try {
    if (!bound.validity.valid || bound.value === "")
      throw Error("Choose a bound from 0 to 50 first.")
    link.value = await makeLink({
      language: language.value,
      backend: backend.value,
      example: example.value,
      mode: mode.value,
      property: property.value,
      bound: String(Number(bound.value)),
      source: editor.text(),
    })
    button("copyLink").disabled = false
    info.textContent =
      link.value.length.toLocaleString() +
      " characters · " +
      (link.value.length > 8000
        ? "Some apps may truncate this long link."
        : "Anyone with the link can read your code.")
    link.focus()
    link.select()
  } catch (e) {
    info.textContent = String(e)
  }
}
button("copyLink").onclick = async () => {
  try {
    await navigator.clipboard.writeText(link.value)
    info.textContent = "Link copied"
  } catch {
    link.focus()
    link.select()
    info.textContent = "Copy the selected link manually."
  }
}
async function start() {
  if (!location.hash.startsWith("#r=")) return loadExample(true)
  try {
    const s = await decodeLink(location.hash)
    if (!Array.from(example.options).some((o) => o.value === s.example))
      throw Error("Unknown example")
    language.value = s.language
    backend.value = s.backend
    example.value = s.example
    drafts.set(s.example + (s.language === "tla" ? ".tla" : ".qnt"), s)
    await loadExample(false)
  } catch {
    await loadExample(false)
    status("Invalid share link", "bad", "alert")
    result.textContent =
      "The link may be incomplete or from a newer version. Loaded the example without running it."
  }
}
// Static hosts such as GitHub Pages cannot configure COOP and COEP.
// The offline worker supplies these for the app within this project only.
async function launch() {
  const connection = (
    navigator as Navigator & { connection?: { saveData?: boolean } }
  ).connection
  if (
    "serviceWorker" in navigator &&
    (!crossOriginIsolated || !connection?.saveData)
  ) {
    const registration = navigator.serviceWorker.register(
      "./offline.js" + new URL(import.meta.url).search,
      {
        scope: "./",
      },
    )
    if (!crossOriginIsolated && !navigator.serviceWorker.controller) {
      status("Preparing local checker")
      try {
        await registration
        await Promise.race([
          navigator.serviceWorker.ready,
          new Promise((_, reject) => setTimeout(reject, 30000)),
        ])
        location.reload()
        return
      } catch {
        console.warn("Local isolation unavailable")
      }
    } else
      void registration.catch(() => console.warn("Offline caching unavailable"))
  }
  await start()
}
void launch()
