// books.m0.cl: the PDF of sides A and B, after verifying an e-mail address, with that address
// and the IP address in the footer. Setup: README.md in this directory.
import { authorize, cleanEmail, isAdmin, networkName } from "./access.js";
import { readFigures, readOptions } from "./admin.js";
import { anonymizeOld, anonymizePerson } from "./anonymize.js";
import { createSession, randomCode, readSession, sameText, sign } from "./crypto.js";
import { codeMail } from "./mail.js";
import { markBytes } from "./mark.js";
import { adminPage, booksPage, dataPage, codePage, emailPage, messagePage, privacyPage } from "./pages.js";

const MINUTE = 60_000, HOUR = 60 * MINUTE, DAY = 24 * HOUR;
const CODE_LIFE = 10 * MINUTE, CODE_REPEAT = MINUTE, CODE_ATTEMPTS = 5, SESSION_LIFE = 7 * DAY;
// Code requests per hour. A university network shares few addresses among many people.
const PER_EMAIL = 5, PER_IP = 5, PER_ALLOWED_IP = 100;
const COOKIE = "__Host-session";

const HEADERS = {
  "Cache-Control": "no-store",
  "Content-Security-Policy": "default-src 'none'; style-src 'unsafe-inline'; form-action 'self'; base-uri 'none'; frame-ancestors 'none'",
  "Strict-Transport-Security": "max-age=31536000",
  "X-Content-Type-Options": "nosniff",
};
const page = (html, status = 200) =>
  new Response(html, { status, headers: { ...HEADERS, "Content-Type": "text/html; charset=utf-8" } });
const redirect = (location, cookie) =>
  new Response(null, { status: 303, headers: { ...HEADERS, Location: location, ...(cookie && { "Set-Cookie": cookie }) } });
const cookie = (value, seconds) => `${COOKIE}=${value}; Path=/; Max-Age=${seconds}; Secure; HttpOnly; SameSite=Lax`;

// Counts one use of `key` and tells whether it is still within `maximum`.
async function within(db, key, maximum, life, now) {
  const row = await db.prepare(
    `INSERT INTO limits (key, count, expires) VALUES (?1, 1, ?2)
     ON CONFLICT (key) DO UPDATE SET
       count = CASE WHEN expires <= ?3 THEN 1 ELSE count + 1 END,
       expires = CASE WHEN expires <= ?3 THEN ?2 ELSE expires END
     RETURNING count`).bind(key, now + life, now).first();
  return row.count <= maximum;
}

async function sendCode(env, email, code) {
  const response = await fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: { Authorization: `Bearer ${env.RESEND_API_KEY}`, "Content-Type": "application/json" },
    body: JSON.stringify({
      from: env.MAIL_FROM,
      to: [email],
      reply_to: "books@m0.cl",
      ...codeMail(code),
    }),
  });
  if (!response.ok) console.error("Resend", response.status); // never log the address or the code
}

async function hasConsent(db, email) {
  return await db.prepare("SELECT 1 FROM consents WHERE email = ?").bind(email).first() !== null;
}
async function hasData(db, email) {
  return await hasConsent(db, email) || await db.prepare("SELECT 1 FROM downloads WHERE email = ?").bind(email).first() !== null;
}

async function requestCode(env, context, ip, form, next, now) {
  const network = networkName(ip);
  const email = cleanEmail(form.get("email"));
  if (!email) return page(emailPage({ next, ip, network, message: "Revise el correo: no parece una dirección válida." }), 400);
  // To see and anonymize what is saved there is nothing to accept, and that session cannot download.
  const data = next === "/mis-datos";
  if (!data && form.get("accept") !== "1") return page(emailPage({ next, ip, network, message: "Para continuar, marque la casilla de aceptación." }), 400);
  const wait = () => page(emailPage({ next, ip, network, message: "Se pidieron demasiados códigos. Intente de nuevo en una hora." }), 429);
  // Limits first, for any address: the answer does not reveal who is authorized.
  const ipKey = await sign(env.SESSION_SECRET, `ip:${ip}`);
  if (!await within(env.DB, `ip:${ipKey}`, network ? PER_ALLOWED_IP : PER_IP, HOUR, now)) return wait();
  if (!await within(env.DB, `email:${email}`, PER_EMAIL, HOUR, now)) return wait();
  const sent = await env.DB.prepare("SELECT count FROM limits WHERE key = 'sent' AND expires > ?").bind(now).first();
  if (sent?.count >= Number(env.DAILY_EMAILS)) {
    console.error("Daily e-mail limit reached");
    return page(emailPage({ next, ip, network, message: "Se alcanzó el máximo de códigos por hoy. Intente mañana." }), 503);
  }

  const via = data ? await hasData(env.DB, email) && "data" : await authorize(env.DB, ip, email);
  if (via) {
    await within(env.DB, "sent", Number(env.DAILY_EMAILS), DAY, now); // count this message
    const code = randomCode();
    await env.DB.prepare("INSERT OR REPLACE INTO codes (email, hash, via, ip, expires, attempts) VALUES (?, ?, ?, ?, ?, 0)")
      .bind(email, await sign(env.SESSION_SECRET, `code:${email}:${code}`), via, ip, now + CODE_LIFE).run();
    context.waitUntil(sendCode(env, email, code)); // after the answer, which takes the same for everyone
  }
  return page(codePage({ next, email }));
}

async function verifyCode(env, form, session, manifest, next, now) {
  const email = cleanEmail(form.get("email"));
  const code = String(form.get("code") ?? "").replace(/\s/g, "");
  if (!email) return page(messagePage("Solicitud no válida", "Pida un código nuevo."), 400);
  const home = ["/admin", "/mis-datos"].includes(next) ? next : "/";
  // With the session of this address already open (back to the form), there is nothing to verify.
  // Except if it cannot download: the new code may come from an authorized network.
  if (session?.email === email && !["admin", "data"].includes(session.via)) return redirect(home);
  const wrong = () => page(codePage({ next, email, message: "El código no es correcto o ya venció." }), 403);
  // Each try is counted in the same statement that reads the code.
  const row = await env.DB.prepare(
    "UPDATE codes SET attempts = attempts + 1 WHERE email = ? AND expires > ? AND attempts < ? RETURNING hash, via, ip")
    .bind(email, now, CODE_ATTEMPTS).first();
  if (!row || !sameText(row.hash, await sign(env.SESSION_SECRET, `code:${email}:${code}`))) return wrong();
  // Single use, except for one minute: a double click sends the form twice and the reader sees the second answer.
  await env.DB.prepare("UPDATE codes SET expires = MIN(expires, ?) WHERE email = ? AND hash = ?")
    .bind(now + CODE_REPEAT, email, row.hash).run();
  // The box was checked when asking for the code; only now is it known that the address is theirs.
  if (row.via !== "data") {
    await env.DB.prepare("INSERT INTO consents (at, email, version) VALUES (?, ?, ?)")
      .bind(new Date(now).toISOString(), email, manifest.version).run();
  }
  const token = await createSession(env.SESSION_SECRET, email, row.via, row.ip, now + SESSION_LIFE);
  return redirect(home, cookie(token, SESSION_LIFE / 1000));
}

// current.json, written by site/release.py: version, and for each PDF its key and reserved bytes.
async function readManifest(env) {
  const object = await env.BUCKET.get("current.json");
  return object ? object.json() : null;
}

async function download(env, context, request, ip, session, manifest, bookId, side, now) {
  const file = manifest.books[bookId].sides[side];
  const end = file.offset + file.length;
  const headers = {
    ...HEADERS,
    "Content-Type": "application/pdf",
    "Content-Length": String(file.size),
    "Content-Disposition": `attachment; filename="${file.name}"`,
  };
  if (request.method === "HEAD") return new Response(null, { headers });

  const date = new Intl.DateTimeFormat("es-CL", { timeZone: "America/Santiago", day: "2-digit", month: "2-digit", year: "numeric" })
    .format(now).replace(/\//g, "-");
  const mark = markBytes(session.email, ip, date, file.length);
  // The parts around the mark go from R2 to the reader without passing through JavaScript.
  const [head, tail] = await Promise.all([
    env.BUCKET.get(file.key, { range: { offset: 0, length: file.offset } }),
    env.BUCKET.get(file.key, { range: { offset: end, length: file.size - end } }),
  ]);
  if (!head || !tail || head.size !== file.size) throw new Error(`${file.key} does not match current.json`);
  await env.DB.prepare("INSERT INTO downloads (at, email, book, side, version, via, code_ip, ip) VALUES (?, ?, ?, ?, ?, ?, ?, ?)")
    .bind(new Date(now).toISOString(), session.email, bookId, side, manifest.version, session.via, session.codeIp ?? null, ip).run();

  const { readable, writable } = new FixedLengthStream(file.size);
  context.waitUntil((async () => {
    await head.body.pipeTo(writable, { preventClose: true });
    const writer = writable.getWriter();
    await writer.write(mark);
    writer.releaseLock();
    await tail.body.pipeTo(writable);
  })().catch(() => {})); // the reader cancelled the download
  return new Response(readable, { headers });
}

async function personPage(env, session, manifest, message) {
  const [downloads, consents] = (await env.DB.batch([
    env.DB.prepare("SELECT * FROM downloads WHERE email = ? ORDER BY id DESC").bind(session.email),
    env.DB.prepare("SELECT * FROM consents WHERE email = ? ORDER BY id DESC").bind(session.email),
  ])).map((answer) => answer.results);
  return dataPage({ session, manifest, downloads, consents, message });
}

export async function handle(request, env, context, now = Date.now()) {
  const url = new URL(request.url);
  const ip = request.headers.get("CF-Connecting-IP") ?? "";
  const manifest = await readManifest(env);
  if (!manifest) return page(messagePage("Aún no hay libros", "Los PDF todavía no están disponibles. Vuelva más tarde."), 503);
  const isBook = (path) => {
    const [, book, side, ...rest] = path.split("/");
    return rest.length === 0 && Object.hasOwn(manifest.books, book) && Object.hasOwn(manifest.books[book].sides, side ?? "")
      ? [book, side] : null;
  };

  const token = (request.headers.get("Cookie") ?? "").split(/;\s*/).find((c) => c.startsWith(`${COOKIE}=`))?.slice(COOKIE.length + 1);
  let session = await readSession(env.SESSION_SECRET, token, now);
  // Without consent (older than this rule, or withdrawn in /mis-datos) the session is not valid.
  if (session && session.via !== "data" && !await hasConsent(env.DB, session.email)) session = null;

  if (request.method === "POST") {
    if (request.headers.get("Origin") !== url.origin) return page(messagePage("Solicitud no válida", "Vuelva a intentarlo desde esta página."), 403);
    if (url.pathname === "/salir") return redirect("/", cookie("", 0));
    if (!["/codigo", "/verificar", "/mis-datos"].includes(url.pathname)) return page(messagePage("Página no encontrada", "Revise el enlace."), 404);
    if (url.pathname === "/mis-datos") {
      if (!session) return redirect("/mis-datos");
      const answer = await request.formData().catch(() => new FormData());
      if (answer.get("confirm") !== "1") return page(await personPage(env, session, manifest, "Para continuar, marque la casilla."), 400);
      await anonymizePerson(env.DB, session.email, now);
      return redirect("/anonimizado", cookie("", 0));
    }
    const form = await request.formData().catch(() => new FormData());
    const wanted = String(form.get("next") ?? "");
    const next = isBook(wanted) || ["/admin", "/mis-datos"].includes(wanted) ? wanted : "/";
    return url.pathname === "/codigo" ? requestCode(env, context, ip, form, next, now) : verifyCode(env, form, session, manifest, next, now);
  }
  if (request.method !== "GET" && request.method !== "HEAD") return page(messagePage("Solicitud no válida", "Método no permitido."), 405);

  if (url.pathname === "/privacidad") return page(privacyPage({ manifest }));
  if (url.pathname === "/anonimizado") return page(messagePage("Datos anonimizados", "Sus datos ya no lo identifican en el registro. Para volver a descargar, tendrá que aceptar de nuevo."));
  if (url.pathname === "/mis-datos" && session) return page(await personPage(env, session, manifest));
  if (session?.via === "data") session = null; // only for /mis-datos
  if (url.pathname === "/admin/") return redirect(`/admin${url.search}`);
  const book = isBook(url.pathname);
  if (!["/", "/admin", "/mis-datos"].includes(url.pathname) && !book) return page(messagePage("Página no encontrada", "Revise el enlace."), 404);
  if (!session) return page(emailPage({ next: url.pathname, ip, network: networkName(ip) }));
  if (book) {
    if (session.via === "admin") return page(messagePage("Sin permiso de descarga", "Su correo permite ver la administración, pero no descargar los libros."), 403);
    return download(env, context, request, ip, session, manifest, ...book, now);
  }
  // Asked on every visit: removing an address from the table takes effect at once.
  const admin = await isAdmin(env.DB, session.email);
  if (url.pathname === "/") return page(booksPage({ session, manifest, admin }));
  if (!admin) return page(messagePage("Página no encontrada", "Revise el enlace."), 404);
  const options = readOptions(url.searchParams);
  return page(adminPage({ session, manifest, options, figures: await readFigures(env.DB, options, now) }));
}

export default {
  async fetch(request, env, context) {
    // LOCAL=1 in .dev.vars, for `wrangler dev`
    if (request.url.startsWith("http:") && !env.LOCAL) return Response.redirect(request.url.replace("http:", "https:"), 301);
    try {
      return await handle(request, env, context);
    } catch (error) {
      console.error(error.message);
      return page(messagePage("Algo falló", "No se pudo completar la solicitud. Intente de nuevo en unos minutos."), 500);
    }
  },
  // Daily: delete expired codes, counters and networks, and anonymize the oldest downloads.
  async scheduled(_event, env) {
    const now = Date.now();
    await env.DB.batch([
      env.DB.prepare("DELETE FROM codes WHERE expires <= ?").bind(now),
      env.DB.prepare("DELETE FROM limits WHERE expires <= ?").bind(now),
      env.DB.prepare("DELETE FROM networks WHERE expires <= ?").bind(now),
    ]);
    await anonymizeOld(env.DB, now);
  },
};
