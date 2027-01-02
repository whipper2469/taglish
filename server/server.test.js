import { test, before, after } from "node:test";
import assert from "node:assert/strict";
import { createServer } from "node:http";
import { createApp, loadConfig } from "./server.js";

let openai, app, url;
let heard = "Kumain ka na ba, bro?";
let failOpenAI = false;
let rejectHints = false;
const calls = [];

const listen = (s) => new Promise((r) => s.listen(0, "127.0.0.1", () => r(`http://127.0.0.1:${s.address().port}`)));

before(async () => {
  openai = createServer(async (req, res) => {
    const chunks = [];
    for await (const c of req) chunks.push(c);
    calls.push({ path: req.url, auth: req.headers.authorization, body: Buffer.concat(chunks).toString() });
    if (failOpenAI) {
      res.writeHead(429);
      return res.end('{"error":{"type":"insufficient_quota","message":"sk-secret"}}');
    }
    if (rejectHints && calls.at(-1).body.includes("languages[]")) {
      res.writeHead(400);
      return res.end("unsupported language");
    }
    res.end(JSON.stringify(req.url.endsWith("transcriptions")
      ? { text: heard }
      : { choices: [{ message: { content: " Have you eaten yet, bro? " } }] }));
  });
  const base = await listen(openai);
  app = createApp(loadConfig({ OPENAI_API_KEY: "sk-secret", APP_TOKEN: "tok", OPENAI_BASE_URL: base, MAX_PER_MINUTE: "5" }));
  url = await listen(app);
});
after(() => { app.close(); openai.close(); });

const post = (opts = {}) => fetch(`${url}/translate?${opts.q ?? "from=tagalog&to=english"}`, {
  method: "POST",
  headers: { Authorization: `Bearer ${opts.token ?? "tok"}` },
  body: opts.body ?? "audio",
});

test("refuses to start without secrets", () => {
  assert.throws(() => loadConfig({ APP_TOKEN: "x" }), /OPENAI_API_KEY/);
  assert.throws(() => loadConfig({ OPENAI_API_KEY: "x" }), /APP_TOKEN/);
});

test("rejects a wrong token, unknown language, empty and oversized audio without calling OpenAI", async () => {
  assert.equal((await post({ token: "nope" })).status, 401);
  assert.equal((await post({ q: "from=constructor&to=english" })).status, 400);
  assert.equal((await post({ body: "" })).status, 400);
  // The server may answer 413 or drop the connection while the upload is still going.
  const big = await post({ body: Buffer.alloc(11 * 1024 * 1024) }).then((r) => r.status, () => 413);
  assert.equal(big, 413);
  assert.equal(calls.length, 0);
});

test("transcribes, translates, handles silence and errors, then rate limits", async () => {
  const ok = await post();
  assert.equal(ok.status, 200);
  assert.deepEqual(await ok.json(), { original: heard, translated: "Have you eaten yet, bro?" });
  assert.equal(calls[0].auth, "Bearer sk-secret");
  assert.match(calls[0].body, /gpt-transcribe/);
  assert.equal(JSON.parse(calls[1].body).messages[1].content, heard);

  assert.match(calls[1].body, /spoken English/);

  calls.length = 0;
  assert.equal((await post({ q: "from=english&to=ilocano" })).status, 200);
  assert.match(calls[1].body, /spoken Ilocano/);

  rejectHints = true;
  assert.equal((await post()).status, 200);
  rejectHints = false;

  heard = " ";
  assert.equal((await post()).status, 422);

  failOpenAI = true;
  const failed = await post();
  assert.equal(failed.status, 502);
  const failedBody = await failed.text();
  assert.match(failedBody, /out of credits/);
  assert.doesNotMatch(failedBody, /sk-secret/);

  assert.equal((await post()).status, 429);
});
