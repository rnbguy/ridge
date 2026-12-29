import { chromium } from "playwright-core"
import { mkdir } from "node:fs/promises"
const browser = await chromium.launch()
const folder = "../runs/carbon/screens"
await mkdir(folder, { recursive: true })
try {
  const page = await browser.newPage({ hasTouch: true, isMobile: true })
  await page.setViewportSize({ width: 390, height: 844 })
  await page.goto(process.env.CHECK_URL ?? "http://127.0.0.1:8000")
  await page.waitForSelector("#trace:not([hidden])")
  for (const [width, height, colorScheme] of [
    [320, 568, "light"],
    [390, 844, "dark"],
    [640, 360, "dark"],
    [600, 800, "light"],
    [768, 1024, "dark"],
    [844, 390, "light"],
    [1024, 768, "light"],
    [1366, 768, "dark"],
    [1440, 900, "light"],
  ] as const) {
    await page.setViewportSize({ width, height })
    await page.emulateMedia({ colorScheme })
    await page.evaluate(async () => {
      await document.fonts.ready
      await new Promise((r) =>
        requestAnimationFrame(() => requestAnimationFrame(r)),
      )
    })
    const path = folder + "/" + width + ".png"
    await page.screenshot({ path })
    const dimensions = await page.evaluate(() => [
      document.body.scrollWidth,
      document.body.scrollHeight,
    ])
    console.log(path, dimensions)
    if (dimensions[0] > width + 1 || dimensions[1] > height + 1)
      throw Error("Overflow at " + width)
  }
  await page.selectOption("#language", "quint")
  await page.waitForFunction(
    () => document.querySelector("#module")?.textContent === "countdown.qnt",
  )
  await page.selectOption("#example", "commit")
  await page.waitForFunction(
    () => document.querySelector("#module")?.textContent === "commit.qnt",
  )
  await page.selectOption("#backend", "stla")
  await page.click("#run")
  await page.waitForSelector("#run:not([hidden])")
  for (const [width, height] of [
    [320, 568],
    [390, 844],
    [640, 360],
    [768, 1024],
    [1366, 768],
  ]) {
    await page.setViewportSize({ width, height })
    await page.emulateMedia({ colorScheme: width === 390 ? "light" : "dark" })
    await page.screenshot({ path: folder + "/quint" + width + ".png" })
    await page.click("#generated")
    await page.waitForSelector("#preview .cm-lineNumbers")
    await page.evaluate(
      () =>
        new Promise((r) =>
          requestAnimationFrame(() => requestAnimationFrame(r)),
        ),
    )
    await page.screenshot({ path: folder + "/generated" + width + ".png" })
    console.log(
      "Generated",
      width,
      await page.evaluate(() => [
        document.body.scrollWidth,
        document.body.scrollHeight,
        document.querySelector("#preview .cm-lineNumbers")?.childElementCount,
      ]),
    )
    await page.click("#resultsTab")
  }
} finally {
  await browser.close()
}
