// node --test   (Node 22.13 or later), or: deno test -A --no-check
// D1 is replaced by SQLite in memory, R2 by a Map and Resend by an array.
import assert from "node:assert/strict";
import { Buffer } from "node:buffer";
import { readFileSync } from "node:fs";
import { DatabaseSync } from "node:sqlite";
import { test } from "node:test";
import { cleanEmail, inDomain, inNetwork } from "../src/access.js";
import { CATEGORIES, DOMAINS, NETWORKS } from "../src/allowed.js";
import { createSession } from "../src/crypto.js";
import { networkOf } from "../src/networks.js";
import worker, { handle } from "../src/index.js";
import { markBytes } from "../src/mark.js";

const ORIGIN = "https://books.m0.cl";
const UBB = "146.83.10.20", HOME = "190.160.1.1";
const MINUTE = 60_000, DAY = 24 * 60 * MINUTE;
const START = Date.UTC(2027, 2, 1, 12);

globalThis.FixedLengthStream = class extends TransformStream {
  constructor(size) {
    let seen = 0;
    super({
      transform(chunk, controller) { seen += chunk.length; controller.enqueue(chunk); },
      flush() { if (seen !== size) throw new Error(`expected ${size} bytes, got ${seen}`); },
    });
  }
};

function d1() {
  const database = new DatabaseSync(":memory:");
  database.exec(readFileSync(new URL("../schema.sql", import.meta.url), "utf8"));
  const prepare = (sql) => {
    let values = [];
    const statement = {
      bind(...v) { values = v; return statement; },
      first: async () => database.prepare(sql).get(...values) ?? null,
      run: async () => database.prepare(sql).run(...values),
      all: () => database.prepare(sql).all(...values),
    };
    return statement;
  };
  return { prepare, batch: async (list) => list.map((s) => ({ results: s.all() })) };
}

const PDF = new Uint8Array(200_000).map((_, i) => i % 251);
const FILE = { key: "v1/abc/x-side-a.pdf", name: "x-side-a.pdf", offset: 150_000, length: 1024, size: PDF.length };

// Real answers of Team Cymru
const DNS = {
  "0.10.83.146.origin.asn.cymru.com": ["23140 | 146.83.8.0/21 | CL | lacnic | 1991-01-28"],
  "0.1.160.190.origin.asn.cymru.com": ["22047 | 190.160.0.0/20 | CL | lacnic | 2007-03-22", "22047 | 190.160.0.0/22 | CL | lacnic | 2007-03-22"],
  "0.1.74.152.origin.asn.cymru.com": ["11340 | 152.74.0.0/16 | CL | lacnic | 1991-08-27"],
  "0.0.74.152.origin.asn.cymru.com": ["11340 | 152.74.0.0/16 | CL | lacnic | 1991-08-27"],
  "AS11340.asn.cymru.com": ["11340 | CL | lacnic | 1998-11-09 | AS11340 - Red Universitaria Nacional, CL"],
};

function setup() {
  const objects = new Map([
    ["current.json", new TextEncoder().encode(JSON.stringify({ version: "1", books: { x: { title: "Libro <X>", sides: { a: FILE } } } }))],
    [FILE.key, PDF],
  ]);
  const env = {
    SESSION_SECRET: "test-secret", RESEND_API_KEY: "key", MAIL_FROM: "x <codigo@correo.m0.cl>", DAILY_EMAILS: 100, DB: d1(),
    BUCKET: {
      async get(key, options) {
        const data = objects.get(key);
        if (!data) return null;
        const { offset = 0, length = data.length } = options?.range ?? {};
        const body = new Response(data.slice(offset, offset + length));
        return { size: data.length, body: body.body, json: () => body.json() };
      },
    },
  };
  const mails = [], waiting = [];
  const dns = { asked: [], fails: false };
  globalThis.fetch = async (url, init) => {
    if (url.startsWith("https://cloudflare-dns.com/")) {
      const name = new URL(url).searchParams.get("name");
      dns.asked.push(name);
      if (dns.fails) throw new Error("no answer");
      const data = DNS[name];
      return Response.json(data ? { Status: 0, Answer: data.map((d) => ({ type: 16, data: `"${d}"` })) } : { Status: 3 });
    }
    assert.equal(url, "https://api.resend.com/emails");
    const mail = JSON.parse(init.body);
    const code = mail.text.match(/\d{6}/)[0];
    assert.ok(mail.subject.startsWith(code) && mail.html.includes(`>${code}<`), "same code everywhere");
    mails.push({ to: mail.to[0], code });
    return new Response("{}");
  };
  const context = { waitUntil: (promise) => waiting.push(promise) };
  const client = { env, dns, mails, objects, waiting, now: START, cookie: "" };
  client.get = (path, options = {}) => handle(new Request(ORIGIN + path, {
    method: options.method ?? "GET", headers: { "CF-Connecting-IP": options.ip ?? HOME, Cookie: client.cookie },
  }), env, context, client.now);
  client.post = async (path, fields, { ip = HOME, origin = ORIGIN } = {}) => {
    const response = await handle(new Request(ORIGIN + path, {
      method: "POST", headers: { "CF-Connecting-IP": ip, Origin: origin, Cookie: client.cookie }, body: new URLSearchParams(path === "/codigo" ? { accept: "1", ...fields } : fields),
    }), env, context, client.now);
    const set = response.headers.get("Set-Cookie");
    if (set) client.cookie = set.split(";")[0];
    return response;
  };
  client.login = async (email, ip) => {
    await client.post("/codigo", { email }, { ip });
    return client.post("/verificar", { email, code: client.mails.at(-1)?.code ?? "000000" }, { ip });
  };
  return client;
}
const log = (client) => client.env.DB.prepare("SELECT * FROM downloads").all();
const other = (code) => String((Number(code) + 1) % 1000000).padStart(6, "0");

test("networks: IPv4, IPv6 and limits of the range", () => {
  for (const ip of ["146.83.0.0", "146.83.255.255", "152.74.1.1"]) assert.ok(inNetwork(ip), ip);
  for (const ip of ["146.82.255.255", "146.84.0.0", "8.8.8.8", "", null, "146.83.1", "146.83.1.999", "::146.83.1.1"]) assert.ok(!inNetwork(ip), ip);
  assert.ok(inNetwork("2001:db8:1::5", [["2001:db8::/32", "x"]]));
  assert.ok(!inNetwork("2001:db9::5", [["2001:db8::/32", "x"]]));
  assert.ok(!inNetwork("146.83.1.1", [["::/0", "x"]]));
  assert.ok(NETWORKS.every(([network]) => inNetwork(network.split("/")[0])));
});

test("domains: subdomains yes, look-alikes no", () => {
  for (const e of ["a@ubiobio.cl", "a@alumnos.ubiobio.cl", "a@udec.cl", "a@correounivalle.edu.co"]) assert.ok(inDomain(e), e);
  for (const e of ["a@noubiobio.cl", "a@ubiobio.cl.evil.com", "a@gmail.com", "a@edu.co"]) assert.ok(!inDomain(e), e);
  assert.equal(new Set(DOMAINS.map(([domain]) => domain)).size, DOMAINS.length);
});

test("addresses: cleaned, and strange ones rejected", () => {
  assert.equal(cleanEmail("  Ana.Perez+io@UdeC.cl "), "ana.perez+io@udec.cl");
  for (const e of ["", "ana", "a@b", "a b@udec.cl", "a@udec.cl\nBcc: x@y.cl", "ñ@udec.cl", "a@evil.com@udec.cl", "<a>@udec.cl", `${"a".repeat(65)}@udec.cl`])
    assert.equal(cleanEmail(e), null, e);
});

test("mark: fixed length, any address", () => {
  for (const email of ["a@b.cl", `${"w".repeat(64)}@${"m".repeat(60)}.udec.cl`, "o'higgins(x)\\@udec.cl"]) {
    for (const ip of [HOME, "2800:300:6271:d4a0:1c5b:9aff:fe21:7b3c"]) {
      const mark = new TextDecoder().decode(markBytes(email, ip, "01-03-2027", 1024));
      assert.equal(mark.length, 1024);
      assert.match(mark, /^BT\n[\x20-\x7e\n]+ET\n *\n$/);
      const [first, second] = [...mark.matchAll(/<([0-9a-f]+)>/g)].map((m) => Buffer.from(m[1], "hex").toString("latin1"));
      assert.ok(first.startsWith("Descargado por ") && first.endsWith(` · IP ${ip}`), first);
      assert.equal(second, "Fecha de descarga: 01-03-2027 · Licencia CC BY-NC-SA 4.0");
    }
  }
  // The longest text that fits in the line: narrow letters
  markBytes(`${"'".repeat(64)}@${"i.".repeat(93)}cl`, "2800:300:6271:d4a0:1c5b:9aff:fe21:7b3c", "01-03-2027", 1024);
  for (const ip of ["", "1.2.3.4) Tj"]) assert.throws(() => markBytes("a@b.cl", ip, "01-03-2027", 1024));
});

test("domain: code by e-mail, download with the mark and log", async () => {
  const c = setup();
  assert.match(await (await c.get("/x/a")).text(), /Enviar código/);
  assert.equal((await c.login("ana@alumnos.ubiobio.cl")).status, 303);
  assert.match(await (await c.get("/")).text(), /Libro &lt;X&gt;.*ana@|ana@.*Libro &lt;X&gt;/s);
  const response = await c.get("/x/a");
  assert.equal(response.headers.get("Content-Type"), "application/pdf");
  const bytes = new Uint8Array(await response.arrayBuffer());
  await Promise.all(c.waiting);
  const expected = PDF.slice();
  expected.set(markBytes("ana@alumnos.ubiobio.cl", HOME, "01-03-2027", 1024), FILE.offset);
  assert.deepEqual(bytes, expected);
  const { id, ...row } = log(c)[0];
  assert.deepEqual({ ...row }, { at: "2027-03-01T12:00:00.000Z", email: "ana@alumnos.ubiobio.cl", book: "x", side: "a", version: "1", via: "domain", code_ip: HOME, ip: HOME });
});

test("authorized network: any address, but always with a code", async () => {
  const c = setup();
  await c.post("/codigo", { email: "ana@gmail.com" }, { ip: UBB });
  assert.match(await (await c.get("/x/a", { ip: UBB })).text(), /red autorizada/);
  assert.equal((await c.login("ana@gmail.com", UBB)).status, 303);
  await (await c.get("/x/a")).arrayBuffer(); // later, from home, with the same session
  const { via, code_ip, ip } = log(c)[0];
  assert.deepEqual([via, code_ip, ip], ["ip", UBB, HOME]);
});

test("list: only the listed address", async () => {
  const c = setup();
  await c.env.DB.prepare("INSERT INTO allowed_emails VALUES ('Colega@Gmail.com')").run();
  assert.equal((await c.login("colega@gmail.com")).status, 303);
  await (await c.get("/x/a")).arrayBuffer();
  assert.equal(log(c)[0].via, "list");
});

test("not authorized: no e-mail is sent and the answer is the same", async () => {
  const c = setup();
  const no = await c.post("/codigo", { email: "aaa@gmail.com", next: "/x/a" });
  const yes = await c.post("/codigo", { email: "aaa@udec.cl", next: "/x/a" });
  assert.equal(no.status, yes.status);
  assert.equal((await no.text()).replaceAll("gmail.com", "udec.cl"), await yes.text());
  assert.deepEqual(c.mails.map((m) => m.to), ["aaa@udec.cl"]);
  assert.equal((await c.post("/verificar", { email: "aaa@gmail.com", code: "000000" })).status, 403);
});

test("code: expired, wrong, used twice, replaced, of another address", async () => {
  const c = setup(), email = "ana@udec.cl";
  const verify = async (code, who = email) => (await c.post("/verificar", { email: who, code })).status;
  await c.post("/codigo", { email });
  c.now += 10 * MINUTE;
  assert.equal(await verify(c.mails[0].code), 403, "expired");
  await c.post("/codigo", { email });
  assert.equal(await verify(c.mails[0].code === c.mails[1].code ? other(c.mails[1].code) : c.mails[0].code), 403, "replaced");
  assert.equal(await verify(c.mails[1].code, "eva@udec.cl"), 403, "another address");
  assert.equal(await verify(` ${c.mails[1].code.slice(0, 3)} ${c.mails[1].code.slice(3)}`), 303, "with spaces");
  c.cookie = "";
  c.now += MINUTE;
  assert.equal(await verify(c.mails[1].code), 403, "used twice");
  await c.post("/codigo", { email });
  for (let i = 0; i < 5; i++) assert.equal(await verify(other(c.mails[2].code)), 403, "wrong");
  assert.equal(await verify(c.mails[2].code), 403, "sixth attempt, right code");
});

test("code sent twice: double click, or back to the form with the session open", async () => {
  const c = setup(), email = "ana@udec.cl";
  const verify = async (code, who = email) => (await c.post("/verificar", { email: who, code })).status;
  await c.post("/codigo", { email });
  const { code } = c.mails[0];
  assert.equal(await verify(code), 303);
  c.cookie = ""; // the second click leaves before the first answer arrives
  assert.equal(await verify(other(code)), 403, "wrong code");
  c.now += MINUTE - 1;
  assert.equal(await verify(code), 303, "double click");
  c.now += MINUTE;
  assert.equal(await verify(code), 303, "session already open");
  assert.equal(await verify(code, "eva@udec.cl"), 403, "session of another address");
  c.cookie = "";
  assert.equal(await verify(code), 403, "the repeat does not extend the minute");
});

test("abuse: limits by address, by network and per day", async () => {
  const c = setup();
  const ask = async (email, ip) => (await c.post("/codigo", { email }, { ip })).status;
  for (let i = 0; i < 5; i++) assert.equal(await ask("ana@udec.cl"), 200);
  assert.equal(await ask("ana@udec.cl", "190.160.1.2"), 429, "same address, another network");
  assert.equal(await ask("otra@gmail.com"), 429, "another address, same network");
  assert.equal(await ask("otra@gmail.com", "190.160.1.2"), 200);
  for (let i = 0; i < 95; i++) assert.equal(await ask(`q${i}@udec.cl`, UBB), 200, `classroom ${i}`);
  assert.equal(c.mails.length, 100);
  for (const email of ["r@udec.cl", "r@gmail.com"]) assert.equal(await ask(email, "190.160.1.3"), 503);
  assert.equal(c.mails.length, 100);
  c.now += DAY;
  assert.equal(await ask("ana@udec.cl"), 200);
});

test("session: expires in 7 days and cannot be forged", async () => {
  const c = setup();
  await c.login("ana@udec.cl");
  const good = c.cookie;
  c.now += 7 * DAY - 1;
  assert.match(await (await c.get("/")).text(), /Correo verificado/);
  c.now += 1;
  assert.doesNotMatch(await (await c.get("/")).text(), /Correo verificado/);
  c.now = START;
  const forged = await createSession("another-secret", "eva@udec.cl", "list", HOME, START + DAY);
  for (const bad of [`__Host-session=${forged}`, good.slice(0, -2), "__Host-session=x", "__Host-session=.", `${forged.split(".")[0]}.${good.split(".")[1]}`]) {
    c.cookie = bad;
    assert.equal((await c.get("/x/a")).headers.get("Content-Type"), "text/html; charset=utf-8", bad);
  }
  assert.equal(log(c).length, 0);
});

test("requests: other origins, unknown pages, HEAD and unsafe input", async () => {
  const c = setup();
  assert.equal((await c.post("/codigo", { email: "ana@udec.cl" }, { origin: "https://evil.com" })).status, 403);
  assert.equal(c.mails.length, 0);
  for (const path of ["/x", "/x/b", "/x/a/", "/y/a", "/current.json", "/v1/abc/x-side-a.pdf", "/constructor/a", "/x/toString"]) assert.equal((await c.get(path)).status, 404, path);
  assert.equal((await c.get("/", { method: "PUT" })).status, 405);
  const html = await (await c.post("/codigo", { email: "ana@udec.cl", next: '//evil.com"><script>' })).text();
  assert.doesNotMatch(html, /evil|<script/);
  await c.login("ana@udec.cl");
  assert.equal((await c.get("/x/a", { method: "HEAD" })).headers.get("Content-Length"), String(PDF.length));
  assert.equal(log(c).length, 0);
});

test("http goes to https", async () => {
  const response = await worker.fetch(new Request("http://books.m0.cl/x/a"), {}, {});
  assert.deepEqual([response.status, response.headers.get("Location")], [301, `${ORIGIN}/x/a`]);
});

test("daily clean-up keeps the log and what is still valid", async () => {
  const c = setup(), now = Date.now(), count = (t) => c.env.DB.prepare(`SELECT * FROM ${t}`).all().length;
  c.now = now - DAY;
  await c.login("ana@udec.cl");
  await (await c.get("/x/a")).arrayBuffer();
  await c.post("/codigo", { email: "ana@udec.cl" });
  c.now = now;
  await c.post("/codigo", { email: "eva@udec.cl" });
  await worker.scheduled({}, c.env);
  assert.deepEqual([count("codes"), count("downloads")], [1, 1]);
  assert.ok(c.env.DB.prepare("SELECT * FROM limits").all().every((row) => row.expires > now));
});

const addAdmin = (client, email) => client.env.DB.prepare("INSERT INTO admin_emails VALUES (?)").bind(email).run();
const insert = (client, email, ip, at = START) => client.env.DB.prepare(
  "INSERT INTO downloads (at, email, book, side, version, via, code_ip, ip) VALUES (?, ?, 'x', 'a', '1', 'ip', ?, ?)")
  .bind(new Date(at).toISOString(), email, ip, ip).run();
const box = (html, id) => html.split(`id="${id}"`)[1].split("</div></div>")[0].split('<div class="box"')[0];

test("admin without download: sees /admin, not the books", async () => {
  const client = setup();
  await addAdmin(client, "Jefe@gmail.com");
  assert.match(await (await client.get("/admin")).text(), /name="next" value="\/admin"/);
  await client.post("/codigo", { email: "jefe@gmail.com", next: "/admin" });
  const verified = await client.post("/verificar", { email: "jefe@gmail.com", code: client.mails[0].code, next: "/admin" });
  assert.equal(verified.headers.get("Location"), "/admin");
  assert.equal((await client.get("/admin")).status, 200);
  const home = await (await client.get("/")).text();
  assert.ok(home.includes('href="/admin"') && !home.includes('href="/x/a"'));
  for (const method of ["GET", "HEAD"]) assert.equal((await client.get("/x/a", { method })).status, 403);
  assert.equal(log(client).length, 0);
  // At the university, a new code also allows downloading, with the session still open
  await client.login("jefe@gmail.com", UBB);
  assert.equal((await client.get("/x/a", { ip: UBB })).status, 200);
  assert.equal((await client.get("/admin")).status, 200);
  // Removed from the table: at once
  await client.env.DB.prepare("DELETE FROM admin_emails").run();
  assert.equal((await client.get("/admin")).status, 404);
});

test("admin: with an authorized domain also downloads; the others do not see /admin", async () => {
  const client = setup();
  await client.login("a@ubiobio.cl");
  assert.equal((await client.get("/admin")).status, 404);
  assert.ok(!(await (await client.get("/")).text()).includes("/admin"));
  await addAdmin(client, "a@ubiobio.cl");
  assert.equal((await client.get("/admin")).status, 200);
  assert.equal((await client.get("/x/a")).status, 200);
  assert.equal(log(client)[0].via, "domain");
});

test("networks: name of the query, IPv4 and IPv6", () => {
  assert.deepEqual(networkOf("152.74.1.20"), { net: "152.74.1.0/24", name: "0.1.74.152.origin.asn.cymru.com" });
  assert.deepEqual(networkOf("2001:4860::8888"), { net: "2001:4860:0::/48", name: "0.0.0.0.0.6.8.4.1.0.0.2.origin6.asn.cymru.com" });
  assert.equal(networkOf(null), null);
});

test("admin: figures, range, provider and cache", async () => {
  const client = setup();
  await addAdmin(client, "a@ubiobio.cl");
  await client.login("a@ubiobio.cl");
  await insert(client, "b@alumnos.ubiobio.cl", "152.74.1.20");
  await insert(client, "b@alumnos.ubiobio.cl", "152.74.1.21");
  await insert(client, "c'<i>@ubiobio.cl", HOME);
  await insert(client, "d@ubiobio.cl", "203.0.113.5");
  await insert(client, "e@ubiobio.cl", null);
  await insert(client, "old@ubiobio.cl", UBB, START - 60 * DAY);
  const html = await (await client.get("/admin")).text();
  assert.match(html, /<b>5<\/b>descargas.*<b>4<\/b>personas.*<b>4<\/b>IP.*<b>2<\/b>proveedores/);
  assert.ok(!html.includes("old@") && !html.includes("<i>") && html.includes("c&#39;&lt;i&gt;@ubiobio.cl"));
  assert.match(box(html, "dominio"), /<td>ubiobio.cl<\/td><td class="n">3<\/td><td class="n">3<\/td>/);
  assert.match(box(html, "proveedor"), /<td>AS11340 Red Universitaria Nacional<\/td><td>CL<\/td><td class="n">2<\/td><td class="n">1<\/td><td class="n">2<\/td>/);
  assert.match(box(html, "rango"), /152\.74\.0\.0\/16 ✓/);
  assert.match(box(html, "rango"), /<td>190\.160\.0\.0\/22<\/td><td>AS22047<\/td>/); // the most specific one
  assert.match(box(html, "rango"), /<td>203\.0\.113\.0\/24<\/td><td>sin dato<\/td>/);
  assert.ok(html.includes("01-03-2027 09:00"), "time of Chile");
  assert.ok(!client.dns.asked.some((name) => name.includes("20.1.74.152")), "only the network is sent");
  // From the cache, also the unknown one; after 7 days only that one is asked again, and after 365, all
  const asked = client.dns.asked.length;
  await client.get("/admin");
  assert.equal(client.dns.asked.length, asked);
  const expires = Object.fromEntries(client.env.DB.prepare("SELECT net, expires FROM networks").all().map((r) => [r.net, r.expires]));
  assert.deepEqual(expires, { "152.74.1.0/24": START + 365 * DAY, "190.160.1.0/24": START + 365 * DAY, "203.0.113.0/24": START + 7 * DAY });
  assert.ok((await (await client.get("/admin?dias=0")).text()).includes("old@"));
});

test("admin: the page works without the service of networks, and asks 20 per visit", async () => {
  const client = setup();
  await addAdmin(client, "a@ubiobio.cl");
  await client.login("a@ubiobio.cl");
  for (let i = 0; i < 25; i++) await insert(client, "a@ubiobio.cl", `198.18.${i}.1`);
  client.dns.fails = true;
  let html = await (await client.get("/admin")).text();
  assert.ok(html.includes("Redes sin consultar: 25") && html.includes("198.18.0.0/24"));
  client.dns.fails = false;
  client.dns.asked.length = 0;
  html = await (await client.get("/admin")).text();
  assert.equal(client.dns.asked.length, 20);
  assert.ok(html.includes("Redes sin consultar: 5"));
  assert.ok(!(await (await client.get("/admin")).text()).includes("Redes sin consultar"));
});

test("admin: size, pages and values that are not valid", async () => {
  const client = setup();
  await addAdmin(client, "a@ubiobio.cl");
  await client.login("a@ubiobio.cl");
  for (let i = 0; i < 45; i++) await insert(client, `p${String(i).padStart(2, "0")}@ubiobio.cl`, HOME);
  const emails = async (query) => box(await (await client.get(`/admin${query}`)).text(), "correo").match(/p\d\d(?=@)/g);
  const all = [...await emails(""), ...await emails("?correo=2"), ...await emails("?correo=3")];
  assert.equal(all.length, 45);
  assert.equal(new Set(all).size, 45);
  assert.equal((await emails("?top=50")).length, 45);
  assert.equal((await emails("?top=10&correo=5")).length, 5);
  assert.deepEqual(await emails("?correo=999"), await emails("?correo=3"));
  for (const query of ["?top=9999", "?top=-1", "?correo=abc", "?correo=0", "?correo=1e9", "?dias=5"]) assert.deepEqual(await emails(query), await emails(""), query);
  const html = await (await client.get("/admin?dias=7&top=10&correo=2&ultimas=3")).text();
  assert.ok(html.includes('href="/admin?dias=7&amp;top=10&amp;ultimas=3&amp;correo=3#correo"'));
  assert.ok(html.includes('href="/admin?dias=30&amp;top=10"') && html.includes('href="/admin?dias=7&amp;top=50"'));
  assert.ok(html.includes("11–20 de 45") && html.includes("Página 2 de 5"));
});

test("consent: required, and saved with its version once the address is verified", async () => {
  const client = setup(), consents = () => client.env.DB.prepare("SELECT at, email, version FROM consents").all().map((r) => ({ ...r }));
  assert.equal((await client.post("/codigo", { email: "ana@udec.cl", accept: "" })).status, 400);
  assert.equal(client.mails.length, 0);
  await client.post("/codigo", { email: "ana@udec.cl" });
  assert.equal(consents().length, 0);
  await client.post("/verificar", { email: "ana@udec.cl", code: client.mails[0].code });
  assert.deepEqual(consents(), [{ at: new Date(START).toISOString(), email: "ana@udec.cl", version: "1" }]);
});

test("pages: IP, networks before domains, privacy and /admin/", async () => {
  const client = setup();
  const home = await (await client.get("/")).text();
  assert.ok(home.includes(`Su IP es <b>${HOME}</b>: no está en una red autorizada`));
  assert.ok(home.indexOf("146.83.0.0/16") < home.indexOf("ubiobio.cl") && home.includes("ufro.cl, ufrontera.cl, ufromail.cl"));
  assert.match(await (await client.get("/", { ip: UBB })).text(), /está en una red autorizada \(REUNA\)/);
  const privacy = await client.get("/privacidad");
  assert.equal(privacy.status, 200);
  const policy = await privacy.text();
  assert.match(policy, /Versión 1</);
  assert.ok(policy.includes("books (arroba) m0.cl") && !/mailto:|books@/.test(policy + home), "nothing for spam");
  const slash = await client.get("/admin/?dias=7");
  assert.deepEqual([slash.status, slash.headers.get("Location")], [303, "/admin?dias=7"]);
});

test("after one year: only domain, range and day; the page counts them as downloads", async () => {
  const client = setup(), now = Date.now(), old = now - 366 * DAY;
  client.now = now;
  await addAdmin(client, "a@ubiobio.cl");
  await client.login("a@ubiobio.cl");
  await insert(client, "rodrigo@linfati.cl", "152.74.1.20", old);
  await insert(client, "eva@gmail.com", "203.0.113.5", old);
  await insert(client, "nn@gmail.com", null, old);
  await insert(client, "ana@udec.cl", "152.74.1.20", now - 364 * DAY);
  await client.env.DB.prepare("INSERT INTO consents (at, email, version) VALUES (?, 'x@y.cl', '1')").bind(new Date(now - 373 * DAY).toISOString()).run();
  await worker.scheduled({}, client.env);
  const rows = () => log(client).map((r) => [r.email, r.ip, r.code_ip, r.at.length]);
  const expected = [
    ["@linfati.cl", "152.74.0.0/16", "152.74.0.0/16", 10],
    ["@gmail.com", "203.0.113.0/24", "203.0.113.0/24", 10],
    ["@gmail.com", null, null, 10],
    ["ana@udec.cl", "152.74.1.20", "152.74.1.20", 24],
  ];
  assert.deepEqual(rows(), expected);
  assert.deepEqual(client.env.DB.prepare("SELECT email FROM consents").all().map((r) => r.email), ["a@ubiobio.cl"]);
  await worker.scheduled({}, client.env);
  assert.deepEqual(rows(), expected, "the second time changes nothing");
  const html = await (await client.get("/admin?dias=0")).text();
  assert.match(html, /<b>4<\/b>descargas.*<b>1<\/b>personas.*<b>1<\/b>IP/);
  assert.match(box(html, "dominio"), /<td>gmail.com<\/td><td class="n">2<\/td><td class="n">0<\/td>/);
  assert.match(box(html, "rango"), /152\.74\.0\.0\/16 ✓<\/td><td>AS11340 Red Universitaria Nacional<\/td><td class="n">2<\/td><td class="n">1<\/td><td class="n">1<\/td>/);
  assert.ok(html.includes("descargas anonimizadas") && !(await (await client.get("/admin")).text()).includes("anonimizadas"));
});

test("domains: every one has a category, in order", () => {
  const order = DOMAINS.map(([, , category]) => Object.keys(CATEGORIES).indexOf(category));
  assert.ok(!order.includes(-1));
  assert.deepEqual(order, [...order].sort((a, b) => a - b));
  assert.equal(new Set(order).size, Object.keys(CATEGORIES).length);
});

test("my data: sees and anonymizes only their own, without being authorized or accepting anything", async () => {
  const client = setup(), me = "juan@gmail.com";
  await client.env.DB.prepare("INSERT INTO allowed_emails VALUES ('juan@gmail.com')").run();
  await client.env.DB.prepare("INSERT INTO admin_emails VALUES ('juan@gmail.com')").run();
  await client.login(me, UBB);
  await (await client.get("/x/a", { ip: UBB })).arrayBuffer();
  await insert(client, "otro@gmail.com", UBB);
  const phone = client.cookie; // session open in another device
  await client.env.DB.prepare("DELETE FROM allowed_emails").run();
  client.cookie = "";
  const form = await (await client.get("/mis-datos")).text();
  assert.ok(form.includes('value="/mis-datos"') && !form.includes('name="accept"'));
  const ask = async (email) => (await (await client.post("/codigo", { email, next: "/mis-datos", accept: "" })).text()).replaceAll(email, "");
  assert.equal(await ask("nadie@udec.cl"), await ask(me), "the answer does not reveal who has data");
  assert.deepEqual(client.mails.map((m) => m.to), [me, me]);
  const verified = await client.post("/verificar", { email: me, code: client.mails[1].code, next: "/mis-datos" });
  assert.equal(verified.headers.get("Location"), "/mis-datos");
  // That session is only for this page
  assert.equal(client.env.DB.prepare("SELECT * FROM consents").all().length, 1);
  assert.match(await (await client.get("/x/a", { ip: UBB })).text(), /name="accept"/);
  assert.match(await (await client.get("/admin")).text(), /name="email"/);
  const html = await (await client.get("/mis-datos")).text();
  assert.ok(html.includes(UBB) && !html.includes("otro@"));
  assert.equal((await client.post("/mis-datos", {})).status, 400);
  assert.equal(log(client)[0].email, me);
  await client.env.DB.prepare("INSERT INTO allowed_emails VALUES ('juan@gmail.com')").run();
  assert.equal((await client.post("/mis-datos", { confirm: "1" })).headers.get("Location"), "/anonimizado");
  assert.deepEqual(log(client).map((r) => [r.email, r.ip, r.code_ip, r.at]), [
    ["@gmail.com", "146.83.8.0/21", "146.83.8.0/21", "2027-03-01"],
    ["otro@gmail.com", UBB, UBB, new Date(START).toISOString()],
  ]);
  for (const table of ["allowed_emails", "admin_emails"]) assert.equal(client.env.DB.prepare(`SELECT * FROM ${table}`).all().length, 1, table);
  // The other device no longer downloads
  client.cookie = phone;
  assert.match(await (await client.get("/x/a", { ip: UBB })).text(), /name="accept"/);
  assert.equal(log(client).length, 2);
  // Without a session nothing is anonymized
  client.cookie = "";
  assert.equal((await client.post("/mis-datos", { confirm: "1" })).status, 303);
  assert.equal(log(client)[1].email, "otro@gmail.com");
  // Linked only from the privacy page
  assert.ok((await (await client.get("/privacidad")).text()).includes('href="/mis-datos"'));
  assert.ok(!(await (await client.get("/")).text()).includes("/mis-datos"));
});
