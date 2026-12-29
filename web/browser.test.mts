import { deflateSync, brotliDecompressSync } from "node:zlib"
import { readFile } from "node:fs/promises"
import assert from "node:assert/strict"
import { chromium } from "playwright-core"

const browser = await chromium.launch()
try {
  const page = await browser.newPage()
  const errors: string[] = []
  page.on("pageerror", (e) => errors.push(e.message))
  page.on("response", (r) => {
    if (!r.ok()) errors.push(r.url() + " " + r.status())
  })
  await page.goto(process.env.CHECK_URL ?? "http://127.0.0.1:8000")
  const ready = async () => {
    await page.waitForSelector("#run:not([disabled]):not([hidden])", {
      timeout: 125000,
    })
  }
  const status = () => page.innerText("#status")
  const output = async () => (await page.textContent("#result")) ?? ""
  async function load(name: string) {
    await page.selectOption("#example", name)
    await page.waitForFunction(
      (n) =>
        document.querySelector("#module")?.textContent?.split(".")[0] === n,
      name,
    )
    await ready()
  }
  async function verify(name: string, depth: number | null, auto = false) {
    if (!auto) {
      await load(name)
      await page.click("#run")
    }
    await ready()
    const backend = await page.inputValue("#backend")
    const label = await status(),
      data = await output()
    console.log(backend, name, label)
    if (depth === null) {
      assert.equal(
        label,
        backend === "ridge"
          ? "No violation through depth 10"
          : "No violation found",
        data.slice(0, 320),
      )
      assert.match(
        data,
        backend === "ridge"
          ? /^No violation through depth 10\./
          : /Exploration complete/,
      )
      return
    }
    if (depth === -1) {
      assert.match(label, /^Temporal violation/, data.slice(0, 350))
      const cycle = JSON.parse(data) as Array<{
        turn: number | { "#bigint": string }
      }>
      assert.deepEqual(
        cycle.map(({ turn }) =>
          Number(typeof turn === "number" ? turn : turn["#bigint"]),
        ),
        [0, 1, 0],
      )
      return
    }
    assert.equal(label, "Violation · depth " + depth, data.slice(0, 300))
    const states: unknown = JSON.parse(data)
    assert(Array.isArray(states))
    assert.equal(states.length, depth + 1)
    if (name === "retry") {
      assert.deepEqual(
        states.map((row) => Number(row.charges["#bigint"] ?? row.charges)),
        [0, 1, 1, 2],
      )
    }
    if (name === "race")
      assert.deepEqual(
        states.map((row) => [row.alice, row.bob]),
        [
          [false, false],
          [false, true],
          [true, true],
        ],
      )
    if (name === "countdown" || name === "queue") {
      const key = name === "queue" ? "used" : "seconds"
      const expected = name === "queue" ? [0, 1, 2, 3, 4] : [3, 2, 1, 0, -1]
      assert.deepEqual(
        states.map((row) => Number(row[key]["#bigint"] ?? row[key])),
        expected,
      )
    }
  }
  async function checkPreview() {
    const code = page.locator("#preview .cm-content")
    await code.waitFor({ state: "visible" })
    assert.equal(await code.getAttribute("contenteditable"), "false")
    assert.equal(await code.getAttribute("aria-readonly"), "true")
    assert(
      (await page
        .locator("#preview .cm-lineNumbers .cm-gutterElement")
        .count()) > 2,
    )
    assert(
      await page
        .locator("#preview .cm-line span")
        .evaluateAll(
          (nodes) =>
            new Set(nodes.map((n) => getComputedStyle(n).color)).size >= 3,
        ),
    )
    const text = await code.innerText()
    assert.match(text, /q_init/)
    assert.equal(await typeColors("#preview"), 3)
    assert.match(text, /@type: Bool;/)
    assert.equal(
      await page.locator("#preview .ridge-type-name").first().innerText(),
      "Bool",
    )
    assert.equal(
      await page.locator("#preview .ridge-type-tag").first().innerText(),
      "@type:",
    )
    await code.click()
    await page.keyboard.type("X")
    assert.equal(await code.innerText(), text)
    await page.focus("#generated")
    await page.keyboard.press("ArrowLeft")
    assert(await page.locator("#resultsTab:focus").count())
    await page.keyboard.press("Enter")
    assert(await page.isHidden("#preview"))
  }
  await ready()
  assert.equal(await page.inputValue("#language"), "tla")
  assert.equal(await page.inputValue("#backend"), "ridge")
  await verify("countdown", 4, true)
  const typeColors = async (root: string) =>
    page.locator(root).evaluate((n) => {
      const fg = (s: string) => getComputedStyle(n.querySelector(s)!).color
      return new Set([
        fg(".ridge-type-tag"),
        fg(".ridge-type-name"),
        fg(".cm-content"),
      ]).size
    })
  assert.equal(await typeColors("#src"), 3)
  assert.equal(
    await page.locator("#src .ridge-type-name").first().innerText(),
    "Int",
  )
  await page.click("#json")
  assert(await page.isVisible("#result"))
  await page.click("#json")
  const depths: Record<string, number> = {
    RecArgs: 2,
    RecNat: 3,
    RecInt: 3,
    EnabledView: 1,
    EnabledBounds: 1,
    RecCapture: 2,
    Mutual: 1,
    MutualTree: 3,
    MapFold: 2,
  }
  assert(await page.isVisible("#trace"))
  for (const model of [
    "Square",
    "SquareSymbol",
    "SquareCapture",
    "SquareWide",
    "SquarePower",
    "ComposeOps",
    "Curried",
    "CurriedState",
    "GraphValues",
    "FunctionSet",
    "GuardedRead",
    "SymbolicFamily",
    "EnabledRecord",
    "GuardedFold",
    "RecArgs",
    "RecCapture",
    "RecGuard",
    "RecAlias",
    "RecNat",
    "RecInt",
    "RecPrefix",
    "ArrayRows",
    "EnabledView",
    "EnabledBounds",
    "Mutual",
    "MutualTree",
    "MutualSet",
    "MapFold",
    "MapGuard",
  ]) {
    const source = await readFile("../corpus/" + model + ".tla", "utf8")
    await page.click("#src .cm-content")
    await page.keyboard.press("Control+a")
    await page.keyboard.insertText(source)
    for (const prop of ["Inv", "Bad"]) {
      await page.fill("#prop", prop)
      await page.click("#run")
      await ready()
      console.log(model, prop, await status())
      assert.equal(
        await status(),
        prop === "Inv"
          ? "No violation through depth 10"
          : "Violation · depth " + (depths[model] ?? 0),
        (await output()).slice(0, 320),
      )
      if (model === "Square" && prop === "Bad")
        assert.match(await page.innerText("#trace"), /i × i/)
    }
  }
  await page.selectOption("#kind", "temporal")
  await page.click("#src .cm-content")
  await page.keyboard.press("Control+a")
  await page.keyboard.insertText(
    await readFile("../corpus/ScalarLoop.tla", "utf8"),
  )
  for (const [prop, expected] of [
    ["Reach", "No violation through depth 10"],
    ["Miss", "Temporal violation · depth 3"],
  ] as const) {
    await page.fill("#prop", prop)
    await page.click("#run")
    await ready()
    assert.equal(await status(), expected)
  }
  await page.selectOption("#kind", "inv")
  await page.selectOption("#backend", "stla")
  for (const model of ["MapFold", "Mutual", "MutualTree"]) {
    const source = await readFile("../corpus/" + model + ".tla", "utf8")
    await page.click("#src .cm-content")
    await page.keyboard.press("Control+a")
    await page.keyboard.insertText(source)
    for (const prop of ["Inv", "Bad"]) {
      await page.fill("#prop", prop)
      await page.click("#run")
      await ready()
      console.log("stla", model, prop, await status())
      assert.equal(
        await status(),
        prop === "Inv"
          ? "No violation found"
          : "Violation · depth " + depths[model],
        (await output()).slice(0, 320),
      )
    }
  }
  await page.selectOption("#backend", "ridge")
  await page.reload()
  await ready()
  const cases = [
    ["countdown", 4],
    ["signal", null],
    ["queue", 4],
    ["race", 2],
    ["lock", null],
    ["transfer", null],
    ["retry", 3],
    ["dedup", null],
    ["commit", null],
    ["starvation", -1],
    ["roundrobin", null],
  ] as const
  const failures: string[] = []
  for (const language of ["tla", "quint"]) {
    if (language === "quint") {
      await page.selectOption("#language", language)
      await page.waitForFunction(
        () =>
          document.querySelector("#module")?.textContent === "roundrobin.qnt",
      )
      assert(await page.isEnabled("#kind"))
    }
    for (const backend of ["ridge", "stla"]) {
      await page.selectOption("#backend", backend)
      assert.equal(await page.isHidden("#bound"), backend === "stla")
      assert.deepEqual(
        await page
          .locator("#example option")
          .evaluateAll((nodes) =>
            nodes.map((n) => (n as HTMLOptionElement).value),
          ),
        cases.map(([n]) => n),
      )
      for (const [name, depth] of cases) {
        try {
          await verify(name, depth)
          if (name === "roundrobin" || name === "starvation") {
            assert.equal(await page.inputValue("#kind"), "temporal")
            await page.selectOption("#kind", "inv")
            assert.equal(
              await page.inputValue("#prop"),
              language === "tla" ? "ValidTurn" : "validTurn",
            )
            await page.selectOption("#kind", "temporal")
          }
          if (language === "quint" && name === "race") {
            const prev = await output()
            await page.click("#generated")
            await checkPreview()
            assert.equal(await output(), prev)
            assert(await page.isVisible("#trace"))
          }
        } catch (e) {
          failures.push(
            language +
              " " +
              backend +
              " " +
              name +
              " " +
              String(e).slice(0, 400),
          )
          console.error(failures.at(-1))
        }
      }
    }
  }
  assert.deepEqual(failures, [])
  await page.selectOption("#language", "tla")
  await page.waitForFunction(
    () => document.querySelector("#module")?.textContent === "roundrobin.tla",
  )
  await page.click("#src .cm-content")
  await page.keyboard.press("Control+Home")
  await page.keyboard.insertText(
    "(* @typeAlias: EVENT =\\n  Sent({ id: Int, tags: Set(Str) }) | Idle(Bool); *)\\n".replaceAll(
      "\\n",
      "\n",
    ),
  )
  assert.equal(
    await page.locator("#src .ridge-type-field").first().innerText(),
    "id",
  )
  assert.equal(
    await page.locator("#src .ridge-type-tag").first().innerText(),
    "@typeAlias:",
  )
  await page.keyboard.press("Control+z")
  await page.selectOption("#language", "quint")
  await page.waitForFunction(
    () => document.querySelector("#module")?.textContent === "roundrobin.qnt",
  )
  await load("race")
  await page.click("#src .cm-content")
  await page.keyboard.press("Control+a")
  await page.keyboard.insertText("module broken {")
  await page.keyboard.press("Control+Enter")
  await ready()
  assert.equal(await status(), "Inconclusive")
  await load("lock")
  await load("race")
  assert.match(await page.innerText("#src .cm-content"), /module broken/)
  page.once("dialog", (d) => d.accept())
  await page.click("#reset")
  await page.click("#generated")
  await ready()
  await checkPreview()
  await page.evaluate(() => {
    document.querySelector<HTMLButtonElement>("#run")!.click()
    document.querySelector<HTMLButtonElement>("#stop")!.click()
  })
  assert.equal(await status(), "Stopped")
  await page.click("#focus")
  assert(await page.isHidden("#report"))
  await page.keyboard.press("Escape")
  assert(await page.isVisible("#report"))
  await page.emulateMedia({ colorScheme: "dark" })
  await page.waitForSelector("html.cds--g100")
  const color = () =>
    page
      .locator("#src .cm-editor")
      .evaluate((e) => getComputedStyle(e).backgroundColor)
  const dark = await color()
  await page.emulateMedia({ colorScheme: "light" })
  await page.waitForSelector("html.cds--white")
  assert.notEqual(await color(), dark)
  await page.click("#theme")
  await page.click('[data-theme="dark"]')
  assert.equal(await color(), dark)
  for (const width of [320, 390, 540, 768, 1024, 1210, 1299, 1300, 1360]) {
    await page.setViewportSize({ width, height: 800 })
    const clashes = await page.evaluate(() => {
      const nodes = Array.from(
        document.querySelectorAll(
          ".bar select,.bar button,#options input,#options select,#options button,.pane-head button",
        ),
      ).filter((e) => e.getBoundingClientRect().width > 0)
      return nodes
        .filter((e, i) => {
          const a = e.getBoundingClientRect()
          return (
            a.x < 0 ||
            a.right > innerWidth + 1 ||
            nodes.slice(i + 1).some((f) => {
              const b = f.getBoundingClientRect()
              return (
                a.left < b.right &&
                a.right > b.left &&
                a.top < b.bottom &&
                a.bottom > b.top
              )
            })
          )
        })
        .map((e) => e.id)
    })
    assert.deepEqual(clashes, [], "overlap at " + width + " " + clashes)
  }
  await page.setViewportSize({ width: 320, height: 660 })
  await page.selectOption("#backend", "ridge")
  await page.selectOption("#kind", "temporal")
  await page.fill("#prop", "eventuallyDone")
  await page.fill("#bound", "17")
  const body =
    "// π 🩸 漢字 repeated comment\n".repeat(1500) + "module Shared {}"
  await page.locator("#src .cm-content").click()
  await page.keyboard.press("Control+a")
  await page.keyboard.insertText(body)
  await page.click("#share")
  await page.waitForSelector("#copyLink:enabled")
  const url = await page.inputValue("#link")
  assert(url.includes("#r=2.") && url.length < body.length / 10)
  console.log("Shared", body.length, "characters in", url.length)
  const raw = brotliDecompressSync(
    Buffer.from(url.split("#r=2.")[1], "base64url"),
  )
  assert.equal(JSON.parse(raw.toString())[6], body)
  const legacy = await browser.newPage()
  await legacy.goto(
    url.split("#")[0] + "#r=1." + deflateSync(raw).toString("base64url"),
  )
  await legacy.waitForSelector("#share:enabled")
  assert.equal(await legacy.inputValue("#prop"), "eventuallyDone")
  await legacy.close()
  const opened = await browser.newPage()
  await opened.goto(url)
  await opened.waitForSelector("#share:enabled")
  assert.equal(await opened.inputValue("#language"), "quint")
  assert.equal(await opened.inputValue("#backend"), "ridge")
  assert.equal(await opened.inputValue("#kind"), "temporal")
  assert.equal(await opened.inputValue("#prop"), "eventuallyDone")
  assert.equal(await opened.inputValue("#bound"), "17")
  assert.equal(await opened.innerText("#status"), "Ready")
  await opened.click("#share")
  await opened.waitForSelector("#copyLink:enabled")
  assert.equal(await opened.inputValue("#link"), url)
  await opened.evaluate(() => {
    Object.defineProperty(navigator, "clipboard", {
      value: {
        writeText: async () => {
          throw new DOMException("Denied", "NotAllowedError")
        },
      },
    })
  })
  await opened.click("#copyLink")
  await opened.getByText("Copy the selected link manually.").waitFor()
  assert.equal(
    await opened
      .locator("#link")
      .evaluate((e: HTMLInputElement) =>
        e.value.slice(e.selectionStart!, e.selectionEnd!),
      ),
    url,
  )
  await opened.evaluate(async () => {
    await navigator.serviceWorker.ready
  })
  await opened.context().setOffline(true)
  await opened.reload({ waitUntil: "domcontentloaded" })
  await opened.waitForSelector("#share:enabled")
  assert.equal(await opened.inputValue("#prop"), "eventuallyDone")
  await opened.click("#share")
  await opened.waitForSelector("#copyLink:enabled")
  assert.equal(await opened.inputValue("#link"), url)
  await opened.context().setOffline(false)
  console.log("Clipboard denial and offline link reload passed")
  const broken = await browser.newPage()
  await broken.goto(url.slice(0, -7))
  await broken.waitForSelector("#status:text('Invalid share link')")
  await broken.close()
  await opened.close()
  assert.deepEqual(errors, [])
  console.log("Editor, themes, cancellation and responsive layout passed")
} finally {
  await browser.close()
}
