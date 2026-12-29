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
} finally {
  await browser.close()
}
