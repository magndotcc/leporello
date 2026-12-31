import test from "node:test"
import assert from "node:assert/strict"
import worker from "./worker.js"

const bucket = () => {
  const all = new Map()
  return {
    all,
    put: async (k, body) => all.set(k, { key: k, data: Buffer.from(await new Response(body).arrayBuffer()), uploaded: new Date() }),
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
