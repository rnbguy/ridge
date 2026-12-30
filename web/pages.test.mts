import { readFile } from "node:fs/promises"
import { chromium } from "playwright-core"
import assert from "node:assert/strict"
const browser = await chromium.launch()
try {
  const page = await browser.newPage()
  page.on("pageerror", (e) => console.error(e.message))
  page.on("response", (r) => {
    if (!r.ok()) console.warn(r.url(), r.status())
  })
  await page.goto(process.env.PAGES_URL ?? "http://127.0.0.1:19826/ridge/")
  await page.waitForSelector("#trace:not([hidden])", { timeout: 60000 })
  assert(await page.evaluate(() => crossOriginIsolated))
  const worker = await page.evaluate(
    () => navigator.serviceWorker.controller?.scriptURL,
  )
  assert.match(worker ?? "", /offline\.js\?v=[0-9a-f]{20}$/)
  await page.click("#share")
  await page.waitForSelector("#copyLink:enabled")
  const link = await page.inputValue("#link")
  assert(link.includes("/ridge/#r=2."))
  console.log(link.length)
  await page.context().setOffline(true)
  await page.goto(link.split("#")[0] + "index.html" + new URL(link).hash)
  await page.waitForSelector("#share:enabled")
  assert.equal(await page.innerText("#status"), "Ready")
  await page.click("#run")
  await page.waitForSelector("#trace:not([hidden])")
  console.log("Isolated, offline and shared", await page.innerText("#status"))
  // Exercise the real packaged workers after disconnecting the network.
  const dir = "../research/audit-9ef270f/fixtures/"
  for (const [file, property, backend, expected, depth] of [
    ["PackageOption", "Inv", "ridge", "ok", 0],
    ["PackageOption", "Inv", "stla", "ok", 0],
    ["Product", "Inv", "ridge", "bad", 1],
    ["Shadow", "Ok", "ridge", "issue", 0],
    ["Terminal", "C", "ridge", "bad", 1],
    ["Terminal", "C", "stla", "ok", 0],
    ["Obligations", "Returns", "ridge", "ok", 0],
    ["Obligations", "Returns", "stla", "bad", 0],
  ] as const) {
    const folder =
      file === "PackageOption" || file === "Obligations" ? "../corpus/" : dir
    const input = await readFile(folder + file + ".tla", "utf8")
    const reply = await page.evaluate(
      (request) =>
        new Promise<{ status: string; states?: unknown[]; text: string }>(
          (resolve, reject) => {
            const worker = new Worker("dist/bridge.js")
            const timer = setTimeout(() => {
              worker.terminate()
              reject(Error("Checker timed out"))
            }, 60000)
            worker.onerror = (error) => {
              clearTimeout(timer)
              worker.terminate()
              reject(Error(error.message))
            }
            worker.onmessage = ({ data }) => {
              if (data.kind !== "result") return
              clearTimeout(timer)
              worker.terminate()
              resolve(data)
            }
            worker.postMessage(request)
          },
        ),
      {
        source: input,
        language: "tla",
        property,
        backend,
        bound: 2,
        mode: property === "Returns" ? "temporal" : "inv",
        preview: false,
      },
    )
    console.log("offline", file, backend, reply.status)
    assert.equal(reply.status, expected, reply.text)
    if (depth) assert.equal(reply.states?.length, depth + 1)
    if (file === "Shadow") assert.match(reply.text, /type|unify/i)
  }
} finally {
  await browser.close()
}
