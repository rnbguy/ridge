import { icon } from "./icons.js"

export function controls() {
  document
    .querySelectorAll<HTMLElement>("[data-icon]")
    .forEach((el) => el.replaceChildren(icon(el.dataset.icon!)))
  const scheme = matchMedia("(prefers-color-scheme: dark)")
  scheme.addEventListener("change", () => {
    if (document.documentElement.dataset.colorMode === "auto") setTheme("auto")
  })
  const themes = document.getElementById("themes")!
  const trigger = document.getElementById("theme")!
  function setTheme(mode: string) {
    if (!["auto", "light", "dark"].includes(mode)) mode = "auto"
    document.documentElement.dataset.colorMode = mode
    const apply = () => {
      document.documentElement.className =
        mode === "dark" || (mode === "auto" && scheme.matches)
          ? "cds--g100"
          : "cds--white"
    }
    apply()
    trigger.replaceChildren(
      icon(
        mode === "auto" ? "device-desktop" : mode === "dark" ? "moon" : "sun",
      ),
    )
    trigger.title = "Theme: " + (mode === "auto" ? "system" : mode)
    themes.querySelectorAll("button").forEach((button) => {
      button.setAttribute("aria-pressed", String(mode === button.dataset.theme))
      button.onclick = () => {
        setTheme(button.dataset.theme!)
        try {
          localStorage.setItem("ridge-theme", button.dataset.theme!)
        } catch {}
        themes.hidePopover()
        trigger.focus()
      }
    })
  }
  try {
    setTheme(localStorage.getItem("ridge-theme") ?? "auto")
  } catch {
    setTheme("auto")
  }
  const focus = document.getElementById("focus")!
  function focusMode(active: boolean) {
    document.body.classList.toggle("focus", active)
    focus.setAttribute("aria-pressed", String(active))
    focus.title = active ? "Show results" : "Focus editor"
    focus.setAttribute("aria-label", focus.title)
    focus.replaceChildren(icon(active ? "screen-normal" : "screen-full"))
  }
  focus.onclick = () => focusMode(!document.body.classList.contains("focus"))
  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && document.body.classList.contains("focus"))
      focusMode(false)
  })
  const sep = document.getElementById("divider")!
  const compact = matchMedia(
    "(max-width:760px) and (min-height:541px), (max-width:760px) and (orientation:portrait)",
  )
  let width = 64,
    height = 58
  const resize = (percent: number) => {
    const value = Math.min(
      compact.matches ? 80 : 74,
      Math.max(28, Math.round(percent)),
    )
    if (compact.matches) height = value
    else width = value
    document.documentElement.style.setProperty(
      compact.matches ? "--vertical" : "--split",
      value + "%",
    )
    sep.setAttribute(
      "aria-orientation",
      compact.matches ? "horizontal" : "vertical",
    )
    sep.setAttribute("aria-valuenow", String(value))
  }
  const current = () => (compact.matches ? height : width)
  compact.addEventListener("change", () => resize(current()))
  resize(current())
  sep.onpointerdown = (e) => sep.setPointerCapture(e.pointerId)
  sep.onpointermove = (e) => {
    if (!sep.hasPointerCapture(e.pointerId)) return
    const rect = sep.parentElement!.getBoundingClientRect()
    resize(
      100 *
        (compact.matches
          ? (e.clientY - rect.top) / rect.height
          : (e.clientX - rect.left) / rect.width),
    )
  }
  sep.onkeydown = (e) => {
    if (!["ArrowUp", "ArrowLeft", "ArrowRight", "ArrowDown"].includes(e.key))
      return
    e.preventDefault()
    resize(current() + (["ArrowLeft", "ArrowUp"].includes(e.key) ? -4 : 4))
  }
  sep.ondblclick = () => resize(compact.matches ? 58 : 64)
  return () => focusMode(false)
}
