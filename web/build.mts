import { build, type PluginBuild } from "esbuild"
import { mkdir, copyFile, readdir, readFile, writeFile } from "node:fs/promises"
await mkdir("dist", { recursive: true })
const common = {
  bundle: true,
  minify: true,
  legalComments: "inline",
  metafile: true,
  target: "es2022",
} as const
const outputs = await Promise.all([
  build({
    ...common,
    entryPoints: ["app.ts"],
    outfile: "dist/editor.js",
    format: "esm",
    loader: { ".svg": "text", ".woff2": "dataurl" },
    plugins: [
      {
        name: "local-plex",
        setup(b: PluginBuild) {
          b.onLoad(
            { filter: /carbon\/styles\/css\/styles\.css$/ },
            async ({ path }) => ({
              loader: "css",
              contents: (await readFile(path, "utf8")).replace(
                /@font-face\s*\{[^}]*\}/g,
                "",
              ),
            }),
          )
        },
      },
    ],
  }),
  build({
    ...common,
    entryPoints: ["bridge.ts"],
    outfile: "dist/bridge.js",
    format: "iife",
  }),
  build({
    ...common,
    entryPoints: ["quint/compiler.ts"],
    outfile: "dist/quint.js",
    format: "esm",
    alias: Object.fromEntries(
      ["assert", "util", "node:util", "path", "fs"].map((k) => [
        k,
        "./quint/shim.cts",
      ]),
    ),
    define: { "process.env.NODE_ENV": '"production"' },
  }),
])
await mkdir("specs", { recursive: true })
await copyFile("../modules/Folds.tla", "specs/RidgeFolds.tla")
await copyFile(
  "../modules/__apalache_internal.tla",
  "specs/__apalache_internal.tla",
)
for (const folder of [
  "../examples",
  "../corpus",
  "../corpus/community",
  "../quint/examples",
]) {
  for (const f of await readdir(folder))
    if (/\.(tla|qnt)$/.test(f)) await copyFile(folder + "/" + f, "specs/" + f)
}
for (const ext of ["js", "wasm"])
  await copyFile(
    "node_modules/z3-solver/build/z3-built." + ext,
    "z3-built." + ext,
  )
const packages = new Set<string>(["z3-solver"])
for (const output of outputs)
  for (const path of Object.keys(output.metafile.inputs)) {
    const name = path.match(/^(.*?node_modules\/(?:@[^/]+\/)?[^/]+)/)?.[1]
    if (name) packages.add(name.replace(/^node_modules\//, ""))
  }
let notices = await readFile("../corpus/community/LICENSE", "utf8")
for (const pkg of packages) {
  const dir = "node_modules/" + pkg
  const f = (await readdir(dir)).find((x) =>
    /^licen[cs]e(\.md|\.txt|\.markdown)?$/i.test(x),
  )
  const spec = JSON.parse(await readFile(dir + "/package.json", "utf8"))
  notices +=
    pkg +
    " " +
    spec.version +
    "\n" +
    (f ? await readFile(dir + "/" + f, "utf8") : spec.license) +
    "\n\n"
}
await writeFile("dist/notices.txt", notices)

import { createHash } from "node:crypto"
await copyFile(
  "node_modules/brotli-wasm/pkg.web/brotli_wasm_bg.wasm",
  "dist/brotli_wasm_bg.wasm",
)
const files = [
  "dist/brotli_wasm_bg.wasm",
  "index.html",
  "ridge.svg",
  "dist/editor.css",
  "dist/editor.js",
  "dist/bridge.js",
  "dist/quint.js",
  "dist/quint.wasm",
  "stla.wasm.gz",
  "stla.mjs",
  "host.mjs",
  "worker.mjs",
  "z3-built.js",
  "z3-built.wasm",
  "ridge.wasm",
  ...(await readdir("specs"))
    .sort()
    .filter((f) => /\.(tla|qnt)$/.test(f))
    .map((f) => "specs/" + f),
]
const digest = createHash("sha256")
for (const path of files) digest.update(path).update(await readFile(path))
await build({
  ...common,
  entryPoints: ["offline.ts"],
  outfile: "dist/offline.js",
  format: "iife",
  define: {
    version: JSON.stringify(digest.digest("hex")),
    files: JSON.stringify(files),
  },
})
await copyFile("dist/offline.js", "offline.js")
// Publish only the offline manifest, its worker and the bundled licenses.
if (process.env.PAGES_DIR) {
  const root = process.env.PAGES_DIR
  for (const name of [
    ...files,
    "offline.js",
    "STLA-LICENSE",
    "LICENSE.txt",
    "dist/notices.txt",
  ]) {
    await mkdir(root + "/" + name.split("/").slice(0, -1).join("/"), {
      recursive: true,
    })
    await copyFile(name, root + "/" + name)
  }
  await writeFile(root + "/.nojekyll", "")
}
