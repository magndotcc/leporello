// Holds print files for a few days so Gelato can fetch them. Runs on Cloudflare Workers with an R2 bucket.
const DAYS = 7
const MOST = 100 * 1024 * 1024
// Limits for people without the password. The total keeps the bucket below what R2 stores for free.
const EACH = 10
const ALL = 8 * 1024 ** 3

const say = (code, body) => Response.json(body, { status: code, headers: { "cache-control": "no-store" } })

/** Compares without giving away how much was right. */
async function same(a, b) {
  const hash = async (s) => new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(s)))
  const [x, y] = await Promise.all([hash(a), hash(b)])
  return x.reduce((d, v, i) => d | (v ^ y[i]), 0) === 0
}

/** Who sent something, as a fingerprint that can't be turned back into an address. It changes every day. */
async function who(request, env) {
  const text = `${env.UPLOAD_KEY}|${new Date().toISOString().slice(0, 10)}|${request.headers.get("cf-connecting-ip")}`
  const hash = new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text)))
  return [...hash.slice(0, 12)].map((b) => b.toString(16).padStart(2, "0")).join("")
}

/** Everything in the bucket, page by page. */
async function* files(env) {
  let cursor
  do {
    const page = await env.FILES.list({ cursor, include: ["customMetadata"] })
    yield* page.objects
    cursor = page.truncated ? page.cursor : undefined
  } while (cursor)
}

/** Why someone without the password can't upload now, if so. */
async function refused(env, from, size) {
  if (env.PER_MINUTE && !(await env.PER_MINUTE.limit({ key: from })).success) return say(429, { message: "Too many uploads. Try again in a minute." })
  let mine = 0
  let total = size
  for await (const f of files(env)) {
    total += f.size
    if (f.customMetadata?.from === from) mine++
  }
  if (mine >= EACH) return say(429, { message: `That's ${EACH} uploads today. Try again tomorrow.` })
  if (total > ALL) return say(507, { message: "The upload service is full right now. Try again tomorrow." })
}

const old = (file) => Date.now() - file.uploaded.getTime() > DAYS * 86400e3

export default {
  async fetch(request, env) {
    const url = new URL(request.url)
    if (url.pathname === "/upload" && request.method === "PUT") {
      const given = request.headers.get("authorization")
      const open = env.OPEN === "yes" && !given
      if (!env.UPLOAD_KEY || (!open && !(await same(given ?? "", `Bearer ${env.UPLOAD_KEY}`)))) return say(401, { message: "The upload password is wrong." })
      const size = Number(request.headers.get("content-length"))
      if (!(size > 0)) return say(411, { message: "The file is empty." })
      if (size > MOST) return say(413, { message: "The file is over 100 MB." })
      const from = open ? await who(request, env) : ""
      const no = open && (await refused(env, from, size))
      if (no) return no
      const key = [...crypto.getRandomValues(new Uint8Array(24))].map((b) => b.toString(16).padStart(2, "0")).join("")
      await env.FILES.put(key, request.body, { httpMetadata: { contentType: "application/pdf" }, customMetadata: { from } })
      const start = await (await env.FILES.get(key, { range: { offset: 0, length: 5 } })).text()
      if (start !== "%PDF-") {
        await env.FILES.delete(key)
        return say(415, { message: "Only PDF files." })
      }
      return say(201, { url: `${url.origin}/f/${key}.pdf` })
    }
    const name = url.pathname.match(/^\/f\/([0-9a-f]{48})\.pdf$/)
    if (name && (request.method === "GET" || request.method === "HEAD")) {
      const file = await env.FILES.get(name[1])
      if (file && !old(file)) {
        const headers = { "content-type": "application/pdf", "content-length": String(file.size), "cache-control": "private, no-store", "x-robots-tag": "noindex", "x-content-type-options": "nosniff" }
        return new Response(request.method === "HEAD" ? null : file.body, { headers })
      }
    }
    return say(404, { message: "Not found." })
  },

  async scheduled(_event, env) {
    const gone = []
    for await (const f of files(env)) if (old(f)) gone.push(f.key)
    while (gone.length) await env.FILES.delete(gone.splice(0, 1000))
  },
}
