import { execFileSync } from "node:child_process"
import {
  mkdir,
  mkdtemp,
  copyFile,
  glob,
  readFile,
  writeFile,
  rm,
  rename,
} from "node:fs/promises"
import { resolve, dirname } from "node:path"

await mkdir("../runs", { recursive: true })
await mkdir("dist", { recursive: true })
const stage = await mkdtemp(resolve("../runs/wasm-"))
function build(cwd: string, target: string, ...packages: string[]) {
  execFileSync(
    "blood",
    [
      "build",
      ...packages,
      "--frozen",
      "--target",
      "wasm32-unknown-unknown",
      "--emit",
      "cdylib",
      "-o",
      target,
    ],
    { cwd, stdio: "inherit" },
  )
}
try {
  // Preserve the locked workspace and RPC capability grants while changing
  // only the staged checker's linker settings. Never copy native libraries.
  for await (const name of glob(
    [
      "package.lock",
      "workspace.blood",
      "{checker,rpc,distribution,parity}/*.blood",
      "quint/{bindings,packages}/*/**/*.blood",
    ],
    { cwd: ".." },
  )) {
    await mkdir(dirname(stage + "/" + name), { recursive: true })
    await copyFile("../" + name, stage + "/" + name)
  }
  const manifest = stage + "/checker/package.blood"
  const spec = await readFile(manifest, "utf8")
  const linked = spec.replace(
    /symbols:[^\n]+/,
    '$&\n   common: Link { ld_flags: ["--allow-undefined"] }',
  )
  if (linked === spec) throw Error("Missing FFI symbols in checker manifest")
  await writeFile(manifest, linked)
  build(stage, stage + "/ridge.wasm", "ridge")
  build(stage, stage + "/quint.wasm", "qwasm")
  await rename(stage + "/ridge.wasm", "ridge.wasm")
  await rename(stage + "/quint.wasm", "dist/quint.wasm")
} finally {
  await rm(stage, { recursive: true, force: true })
}
