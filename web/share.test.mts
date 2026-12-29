import { chromium } from "playwright-core"
import { brotliDecompressSync, deflateSync } from "node:zlib"
import { readFile } from "node:fs/promises"
import assert from "node:assert/strict"

const browser = await chromium.launch()
try {
  const page = await browser.newPage()
  await page.goto(process.env.CHECK_URL ?? "http://127.0.0.1:8000/")
  await page.waitForSelector("#trace:not([hidden])")
  const models = await page
    .locator("#example option")
    .evaluateAll((nodes) =>
      nodes.map((node) => (node as HTMLOptionElement).value),
    )
  console.log("language\tmodel\tdeflate\tbrotli")
  for (const lang of ["tla", "quint"]) {
    await page.selectOption("#language", lang)
    for (const model of models) {
      const name = model + (lang === "tla" ? ".tla" : ".qnt")
      await page.selectOption("#example", model)
      await page.waitForFunction(
        (n) => document.querySelector("#module")?.textContent === n,
        name,
      )
      await page.click("#share")
      await page.waitForSelector("#copyLink:enabled")
      const url = await page.inputValue("#link")
      const [base, data] = url.split("#r=2.")
      const bytes = brotliDecompressSync(Buffer.from(data, "base64url"))
      const snapshot: unknown = JSON.parse(bytes.toString())
      assert(Array.isArray(snapshot))
      assert.equal(snapshot[0], lang)
      assert.equal(snapshot[2], model)
      assert.equal(
        snapshot[6],
        (await readFile("specs/" + name, "utf8")).replace(/\r\n?/g, "\n"),
      )
      console.log(
        [
          lang,
          model,
          base.length + 5 + deflateSync(bytes).toString("base64url").length,
          url.length,
        ].join("\t"),
      )
      await page.click("#closeShare")
    }
  }
} finally {
  await browser.close()
}
