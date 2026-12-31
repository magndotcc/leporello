import test from "node:test"
import assert from "node:assert/strict"
import worker from "./worker.js"

const bucket = () => {
  const all = new Map()
  return {
    all,
    put: async (k, body, o) => {
      const data = Buffer.from(await new Response(body).arrayBuffer())
      all.set(k, { key: k, data, size: data.length, uploaded: new Date(), customMetadata: o?.customMetadata })
    },
    get: async (k, o) => {
      const f = all.get(k)
      if (!f) return null
      const data = o?.range ? f.data.subarray(o.range.offset, o.range.offset + o.range.length) : f.data
      return { ...f, size: data.length, body: data, text: async () => data.toString() }
    },
    delete: async (k) => [k].flat().forEach((x) => all.delete(x)),
    list: async () => ({ objects: [...all.values()], truncated: false }),
  }
}
const put = (env, body, key = "secret") => worker.fetch(new Request("https://r.example/upload", { method: "PUT", body, headers: { authorization: `Bearer ${key}`, "content-length": String(body.length) } }), env)

test("a PDF goes in with the password and comes out by its link", async () => {
  const env = { UPLOAD_KEY: "secret", FILES: bucket() }
  const r = await put(env, "%PDF-1.3 hello")
  assert.equal(r.status, 201)
  const { url } = await r.json()
  assert.equal(await (await worker.fetch(new Request(url), env)).text(), "%PDF-1.3 hello")
  assert.equal((await worker.fetch(new Request(url, { method: "DELETE" }), env)).status, 404)
})

test("no password, no other files, no guessing", async () => {
  const env = { UPLOAD_KEY: "secret", FILES: bucket() }
  assert.equal((await put(env, "%PDF-1.3", "wrong")).status, 401)
  assert.equal((await put({ FILES: bucket() }, "%PDF-1.3", "undefined")).status, 401)
  assert.equal((await put(env, "<html>")).status, 415)
  assert.equal(env.FILES.all.size, 0)
  assert.equal((await worker.fetch(new Request("https://r.example/f/x.pdf"), env)).status, 404)
})

test("old files are gone, even before the nightly clean-up", async () => {
  const env = { UPLOAD_KEY: "secret", FILES: bucket() }
  const { url } = await (await put(env, "%PDF-1.3")).json()
  for (const f of env.FILES.all.values()) f.uploaded = new Date(Date.now() - 8 * 86400e3)
  assert.equal((await worker.fetch(new Request(url), env)).status, 404)
  await worker.scheduled({}, env)
  assert.equal(env.FILES.all.size, 0)
})

const send = (env, body, ip) => worker.fetch(new Request("https://r.example/upload", { method: "PUT", body, headers: { "content-length": String(body.length), "cf-connecting-ip": ip } }), env)

test("without a password it works only where that's allowed", async () => {
  assert.equal((await send({ UPLOAD_KEY: "secret", FILES: bucket() }, "%PDF-1.3", "1.1.1.1")).status, 401)
  const env = { UPLOAD_KEY: "secret", OPEN: "yes", FILES: bucket() }
  assert.equal((await send(env, "%PDF-1.3", "1.1.1.1")).status, 201)
  assert.equal((await put(env, "%PDF-1.3", "wrong")).status, 401)
  assert.ok(!JSON.stringify([...env.FILES.all.values()]).includes("1.1.1.1"))
})

test("open uploads stop at ten a day, at the minute limit and when it's full", async () => {
  const env = { UPLOAD_KEY: "secret", OPEN: "yes", FILES: bucket() }
  for (let i = 0; i < 10; i++) assert.equal((await send(env, "%PDF-1.3", "1.1.1.1")).status, 201)
  assert.equal((await send(env, "%PDF-1.3", "1.1.1.1")).status, 429)
  assert.equal((await send(env, "%PDF-1.3", "2.2.2.2")).status, 201)
  assert.equal((await put(env, "%PDF-1.3")).status, 201)
  assert.equal((await send({ ...env, PER_MINUTE: { limit: async () => ({ success: false }) } }, "%PDF-1.3", "3.3.3.3")).status, 429)
  ;[...env.FILES.all.values()][0].size = 8 * 1024 ** 3
  assert.equal((await send(env, "%PDF-1.3", "3.3.3.3")).status, 507)
})
