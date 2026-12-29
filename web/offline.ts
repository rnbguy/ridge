// Only cache the published build assets. Editor text and link fragments
// never enter the cache. Existing clients keep a consistent build until closed.
declare const version: string
declare const files: string[]
const sw = globalThis as unknown as ServiceWorkerGlobalScope
const prefix = "ridge-static-" + sw.registration.scope + "-"
const cacheName = prefix + version
const assets = new Set(
  files.map((path) => new URL(path, sw.registration.scope).href),
)
sw.addEventListener("install", (event) => {
  event.waitUntil(
    (async () => {
      const cache = await caches.open(cacheName)
      await cache.addAll(
        [...assets].map(
          (url) => new Request(url + "?v=" + version, { cache: "no-cache" }),
        ),
      )
    })(),
  )
})
sw.addEventListener("activate", (event) => {
  event.waitUntil(
    (async () => {
      for (const key of await caches.keys()) {
        if (key.startsWith(prefix) && key !== cacheName)
          await caches.delete(key)
      }
      await sw.clients.claim()
    })(),
  )
})
sw.addEventListener("fetch", (event) => {
  if (event.request.method !== "GET") return
  const url = new URL(event.request.url)
  url.hash = ""
  if (url.search === "?v=" + version) url.search = ""
  if (url.href === sw.registration.scope) url.pathname += "index.html"
  if (!assets.has(url.href)) return
  event.respondWith(
    (async () => {
      const cache = await caches.open(cacheName)
      const original =
        (await cache.match(url.href + "?v=" + version)) ??
        (await fetch(event.request))
      if (!original.ok) return original
      const headers = new Headers(original.headers)
      headers.set("Cross-Origin-Opener-Policy", "same-origin")
      headers.set("Cross-Origin-Embedder-Policy", "require-corp")
      return new Response(original.body, { status: original.status, headers })
    })(),
  )
})
