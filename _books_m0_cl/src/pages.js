// Pages in Spanish. No JavaScript, no external files.
import { PERIODS, SIZES, TABLES } from "./admin.js";
import { CATEGORIES, DOMAINS, NETWORKS } from "./allowed.js";

export const SITE = "https://rlinfati.github.io/lab0-books/";
const LICENSE = "https://creativecommons.org/licenses/by-nc-sa/4.0/deed.es";
const SIDES = { a: "Lado A · Teoría", b: "Lado B · Ejercicios" };

export const escapeHtml = (text) =>
  String(text).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);

const STYLE = `
:root{--blue:#17354A;--orange:#D76A35;--light:#C9D6DF;--background:#F6F8FA;--text:#1E2A33;--muted:#5B6B77;--card:#fff;--border:#DCE3E8}
@media (prefers-color-scheme:dark){:root{--background:#0F1A22;--text:#E4EBF0;--muted:#A3B2BD;--card:#17252F;--border:#2A3A46}}
*{box-sizing:border-box}
body{margin:0;font-family:"Liberation Sans",Arial,Helvetica,sans-serif;background:var(--background);color:var(--text);line-height:1.55}
a{color:inherit}
header{background:var(--blue);color:#fff;padding:36px 16px 30px}
.wrap{max-width:640px;margin:0 auto}
.series{font-size:.8rem;letter-spacing:.12em;color:var(--light);margin:0}
.bar{width:56px;height:5px;background:var(--orange);margin:14px 0 16px}
h1{font-size:clamp(1.5rem,5vw,2.1rem);margin:0;line-height:1.15}
main{padding:28px 16px}
.box{background:var(--card);border:1px solid var(--border);border-radius:10px;padding:20px 22px;margin-bottom:18px}
.box h2{margin:0 0 10px;font-size:1.2rem}
label{display:block;font-weight:700;margin-bottom:6px}
input[type=email],input[type=text]{width:100%;font:inherit;padding:10px 12px;border:1px solid var(--muted);border-radius:6px;background:var(--background);color:var(--text)}
.code{letter-spacing:.4em;font-size:1.4rem}
button,.button{display:inline-block;font:inherit;font-weight:700;background:#B9501F;color:#fff;border:0;border-radius:6px;padding:10px 18px;margin:12px 8px 0 0;text-decoration:none;cursor:pointer}
button.plain{background:none;color:inherit;text-decoration:underline;padding:0;font-weight:400}
.alert{border-left:4px solid var(--orange);padding-left:12px}
.note{color:var(--muted);font-size:.9rem}
footer{padding:0 16px 32px;color:var(--muted);font-size:.9rem}
.wide .wrap{max-width:1100px}
.cards{display:grid;grid-template-columns:repeat(auto-fit,minmax(130px,1fr));gap:12px;margin:18px 0}
.cards .box{margin:0;padding:14px 18px}
.cards b{display:block;font-size:1.7rem;line-height:1.2}
.scroll{overflow-x:auto}
table{border-collapse:collapse;width:100%;font-size:.9rem;font-variant-numeric:tabular-nums}
th,td{text-align:left;padding:6px 14px 6px 0;border-bottom:1px solid var(--border);white-space:nowrap}
th{color:var(--muted)}
.n{text-align:right}
.check{display:flex;gap:10px;font-weight:400;margin:14px 0 0}
.check input{flex:none;width:18px;height:18px;margin:3px 0 0}
details td{white-space:normal}
details table{table-layout:fixed}
details th:first-child{width:38%}
h3{margin:20px 0 4px;font-size:1rem}
summary{font-weight:700;font-size:1.1rem;cursor:pointer}
dt{font-weight:700;margin-top:14px}
dd{margin:2px 0 0}`;

function layout(title, body, wide = false) {
  return `<!doctype html>
<html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex"><title>${escapeHtml(title)}</title><style>${STYLE}</style></head>
<body${wide ? ' class="wide"' : ""}><header><div class="wrap"><p class="series">COLECCIÓN DE LIBROS DE INVESTIGACIÓN OPERATIVA</p>
<div class="bar"></div><h1>${escapeHtml(title)}</h1></div></header>
<main><div class="wrap">${body}</div></main>
<footer><div class="wrap"><p>Rodrigo Linfati · Licencia <a href="${LICENSE}">CC BY-NC-SA 4.0</a> ·
<a href="${SITE}">Volver al sitio de la colección</a></p></div></footer></body></html>`;
}

const notice = (message) => (message ? `<p class="alert" role="alert">${escapeHtml(message)}</p>` : "");
const hidden = (name, value) => `<input type="hidden" name="${name}" value="${escapeHtml(value)}">`;

const NO_DATA = "sin dato";
const count = (number) => String(number).replace(/\B(?=(\d{3})+$)/g, ".");
// Columns: [title, row → text, "n" if it is a number].
function table(columns, rows) {
  const cell = (tag, type, text) => `<${tag}${type ? ` class="${type}"` : ""}>${escapeHtml(text)}</${tag}>`;
  return `<div class="scroll"><table><thead><tr>${columns.map(([title, , type]) => cell("th", type, title)).join("")}</tr></thead>
<tbody>${rows.map((row) => `<tr>${columns.map(([, text, type]) => cell("td", type, type ? count(text(row)) : text(row) ?? NO_DATA)).join("")}</tr>`).join("\n")}</tbody></table></div>`;
}

// Domains of the same university in one row.
const universities = (category) => [...DOMAINS.filter((row) => row[2] === category)
  .reduce((names, [domain, name]) => names.set(name, [...(names.get(name) ?? []), domain]), new Map())];
const ALLOWED = `<details class="box" open><summary>Redes autorizadas</summary>
${table([["Red", (r) => r[0]], ["Institución", (r) => r[1]]], NETWORKS)}</details>
<details class="box" open><summary>Dominios de correo autorizados</summary>
<p class="note">Incluyen sus subdominios.</p>
${Object.entries(CATEGORIES).map(([category, title]) => `<h3>${title}</h3>
${table([["Dominio", (r) => r[1].join(", ")], ["Institución", (r) => r[0]]], universities(category))}`).join("\n")}</details>`;

export function emailPage({ next, ip, network, message }) {
  const title = { "/admin": "Administración", "/mis-datos": "Mis datos" }[next];
  const data = next === "/mis-datos";
  const who = network
    ? `está en una red autorizada (${escapeHtml(network)}). Sirve cualquier correo suyo.`
    : "no está en una red autorizada. Use un correo de un dominio autorizado, o uno que el autor haya autorizado.";
  return layout(title ?? "Descargar los libros en PDF", `<div class="box">${notice(message)}
<p>${title ? "" : "La descarga es gratuita. "}Escriba su correo y le enviaremos un código de 6 dígitos${data ? " para ver y anonimizar sus datos" : ""}.</p>
${title ? "" : `<p>Su IP es <b>${escapeHtml(ip)}</b>: ${who}</p>`}
<form method="post" action="/codigo">${hidden("next", next)}
<label for="email">Correo</label><input type="email" id="email" name="email" required maxlength="254" autocomplete="email" autofocus>
${data ? "" : `<label class="check"><input type="checkbox" name="accept" value="1" required> <span>Acepto que se guarden mi correo, mi dirección IP y la fecha, y que
aparezcan al pie del PDF. Ver <a href="/privacidad">Privacidad</a>.</span></label>`}
<button>Enviar código</button></form></div>${title ? "" : ALLOWED}`);
}

export function codePage({ next, email, message }) {
  return layout("Ingrese el código", `<div class="box">${notice(message)}
<p>Si <b>${escapeHtml(email)}</b> ${next === "/mis-datos" ? "tiene datos guardados" : "está autorizado"}, recibirá un código en unos minutos. Vence en 10 minutos y sirve una sola
vez. Revise también la carpeta de correo no deseado.</p>
<form method="post" action="/verificar">${hidden("next", next)}${hidden("email", email)}
<label for="code">Código</label><input class="code" type="text" id="code" name="code" required inputmode="numeric"
 pattern="[0-9 ]{6,8}" maxlength="8" autocomplete="one-time-code" autofocus>
<button>Verificar</button></form></div>
<p class="note">¿No llegó, o el correo está mal escrito? <a href="${escapeHtml(next)}">Pida otro código</a>.</p>`);
}

const LOGOUT = `<form method="post" action="/salir"><button class="plain">Usar otro correo</button> · <a href="/privacidad">Privacidad</a></form>`;

export function booksPage({ session, manifest, admin }) {
  const link = admin ? `<p><a href="/admin">Administración</a></p>` : "";
  if (session.via === "admin") {
    return layout("Descargar los libros en PDF", `<div class="box"><p>Correo verificado: <b>${escapeHtml(session.email)}</b>.
No tiene permiso para descargar los libros. Si ahora está en una red autorizada, salga con «Usar otro correo» y pida un código nuevo.</p>
</div>${link}${LOGOUT}`);
  }
  const books = Object.entries(manifest.books).map(([id, book]) => `<div class="box"><h2>${escapeHtml(book.title)}</h2>
${Object.keys(book.sides).map((side) => `<a class="button" href="/${escapeHtml(id)}/${side}">${SIDES[side]}</a>`).join("")}</div>`);
  return layout("Descargar los libros en PDF", `${link}<p>Correo verificado: <b>${escapeHtml(session.email)}</b>.</p>
<p>Cada ejemplar lleva al pie su correo, su dirección IP y la fecha, para la trazabilidad de su distribución: permite conocer cómo
circulan los libros. Puede compartirlo según la licencia <a href="${LICENSE}">CC BY-NC-SA 4.0</a>, pero otros verán esos datos.</p>
${books.join("")}<p class="note">Versión ${escapeHtml(manifest.version)}.</p>
${LOGOUT}`);
}

export function dataPage({ session, manifest, downloads, consents, message }) {
  const nothing = downloads.length + consents.length === 0;
  return layout("Mis datos", `<!--email_off--><p>Correo verificado: <b>${escapeHtml(session.email)}</b></p>
<div class="box"><h2>Descargas</h2>${downloads.length ? table([["Fecha (Chile)", (r) => date(r.at)],
    ["Libro", (r) => bookTitle(manifest, r)], ["Lado", (r) => r.side.toUpperCase()], ["Versión", (r) => r.version], ["Vía", (r) => VIA[r.via] ?? r.via],
    ["IP de descarga", (r) => r.ip], ["IP del código", (r) => r.code_ip]], downloads) : "<p>No hay descargas registradas.</p>"}</div>
<div class="box"><h2>Aceptación</h2>${consents.length ? table([["Fecha (Chile)", (r) => date(r.at)], ["Versión", (r) => r.version]], consents)
    : "<p>No hay aceptaciones registradas.</p>"}</div>
${nothing ? "" : `<div class="box"><h2>Anonimizar ahora</h2>${notice(message)}
<p>Se hace solo al cumplirse un año; aquí puede adelantarlo. De su correo quedará solo el dominio, sus direcciones IP se cambiarán por el
rango de su red y de las fechas quedará solo el día. También se borran sus aceptaciones y se cierra su sesión en todos sus equipos.</p>
<p>Las copias que ya descargó conservan sus datos al pie. Si el autor autorizó su correo en forma individual, seguirá en esa lista.</p>
<form method="post" action="/mis-datos"><label class="check"><input type="checkbox" name="confirm" value="1" required>
<span>Entiendo que esto no se puede deshacer.</span></label><button>Anonimizar mis datos</button></form></div>`}${LOGOUT}<!--/email_off-->`, true);
}

export function privacyPage({ manifest }) {
  const version = escapeHtml(manifest.version);
  const items = [
    // Not written as an address, nor linked: programs that collect addresses for spam read this page.
    ["Responsable", `Rodrigo Linfati · books (arroba) m0.cl`],
    ["Qué se guarda", `Al pedir el código: su correo y su dirección IP. Al verificarlo: la fecha y la versión de esta página que aceptó.
En cada descarga: la fecha, su correo, su dirección IP (al pedir el código y al descargar), el libro, el lado, la versión y si entró por
red, dominio o lista autorizada. Una cookie mantiene abierta su sesión durante 7 días.`],
    ["Para qué", `Dar acceso a los libros, evitar abusos, conocer su uso con estadísticas y la trazabilidad de la distribución: saber cómo circulan los ejemplares.`],
    ["Base legal", `Su consentimiento, al marcar la casilla. Puede retirarlo cuando quiera, sin efecto sobre lo ya realizado.`],
    ["Cuánto tiempo", `Un año, o menos si usted lo pide en <a href="/mis-datos">Mis datos</a>. Después el registro se anonimiza: del correo queda solo el dominio (@dominio.tld), la dirección IP se cambia por el
rango de su red y de la fecha queda solo el día. Los códigos y los contadores contra abusos se borran a diario, una vez vencidos. Si el
autor autorizó su correo en forma individual, sigue en esa lista hasta que se retire.`],
    ["El PDF", `Su correo, su dirección IP y la fecha aparecen al pie de las páginas: si lo comparte, otros los verán. Las copias ya
descargadas los conservan; no se pueden borrar desde aquí.`],
    ["Quién ve el registro", `El autor y las personas que él autorice. No se vende ni se publica.`],
    ["Proveedores", `Cloudflare (servicio y base de datos) y Resend (envío del código) procesan estos datos y pueden hacerlo fuera de Chile. Para
las estadísticas se consulta a Team Cymru de qué proveedor es su red: recibe solo la red, nunca su correo ni su dirección IP completa.`],
    ["Seguridad", `Conexión cifrada, acceso con un código enviado al correo y registro privado.`],
    ["Decisiones automatizadas", `Solo comprobar si su red o su correo están autorizados. No se elaboran perfiles.`],
    ["Sus derechos", `En <a href="/mis-datos">Mis datos</a> puede ver lo que está guardado y anonimizarlo de inmediato. También puede pedir acceso,
rectificación, supresión, oposición y portabilidad: escriba desde ese mismo correo a la dirección de arriba.
Si no respondo o rechazo su solicitud, puede reclamar ante la Agencia de Protección de Datos Personales (Chile).`],
  ];
  return layout("Privacidad", `<div class="box"><p class="note">Versión ${version}</p>
<dl>${items.map(([name, text]) => `<dt>${name}</dt><dd>${text}</dd>`).join("\n")}</dl><a class="button" href="/">Volver</a></div>`);
}

export function messagePage(title, message) {
  return layout(title, `<div class="box"><p>${escapeHtml(message)}</p><a class="button" href="/">Volver</a></div>`);
}

const PERIOD_NAMES = { 7: "7 días", 30: "30 días", 365: "1 año", 0: "Todo" };
const VIA = { ip: "red", domain: "dominio", list: "lista" };
const DATE = new Intl.DateTimeFormat("es-CL", {
  timeZone: "America/Santiago", day: "2-digit", month: "2-digit", year: "numeric", hour: "2-digit", minute: "2-digit", hourCycle: "h23",
});
// Only the day in anonymized downloads.
const date = (at) => at.length === 10 ? at.split("-").reverse().join("-") : DATE.format(new Date(at)).replace(",", "").replace(/\//g, "-");
const bookTitle = (manifest, row) => (Object.hasOwn(manifest.books, row.book) ? manifest.books[row.book].title : row.book);
const providerName = (row) => (row.asn === null ? NO_DATA : `AS${row.asn}${row.provider ? ` ${row.provider}` : ""}`);

export function adminPage({ session, manifest, options, figures }) {
  const { total, books, tables, missing } = figures;
  // Changing the period or the size goes back to the first page of every table.
  const url = ({ days = options.days, top = options.top, pages = {} }) =>
    escapeHtml(`/admin?${new URLSearchParams({ dias: days, top, ...pages })}`);
  const choices = (values, current, name, link) => values.map((value) =>
    (value === current ? `<b>${name(value)}</b>` : `<a href="${link(value)}">${name(value)}</a>`)).join(" · ");
  const open = Object.fromEntries(TABLES.filter((name) => tables[name].page > 1).map((name) => [name, tables[name].page]));
  const pager = (name) => {
    const { count: rows, page, last, offset } = tables[name];
    if (last === 1) return "";
    const link = (to, text) => (to < 1 || to > last ? "" : `<a href="${url({ pages: { ...open, [name]: to } })}#${name}">${text}</a>`);
    return `<p class="note">${count(offset + 1)}–${count(Math.min(offset + options.top, rows))} de ${count(rows)} · ${
      [link(page - 1, "‹ Anterior"), `Página ${page} de ${last}`, link(page + 1, "Siguiente ›")].filter(Boolean).join(" · ")}</p>`;
  };
  const section = (name, title, columns) =>
    `<div class="box" id="${name}"><h2>${title}</h2>${table(columns, tables[name].rows)}${pager(name)}</div>`;
  const book = (row) => bookTitle(manifest, row);
  const card = (number, name) => `<div class="box"><b>${count(number)}</b>${name}</div>`;
  const downloads = ["Descargas", (r) => r.downloads, "n"], people = ["Personas", (r) => r.people, "n"], ips = ["IP", (r) => r.ips, "n"];
  const latest = ["Última", (r) => date(r.latest)];
  const mark = (row, text) => (text && row.network ? `${text} ✓` : text);

  return layout("Administración", `<!--email_off--><p><b>${escapeHtml(session.email)}</b> · <a href="/">Libros</a></p>${LOGOUT}
<p>Período: ${choices(PERIODS, options.days, (days) => PERIOD_NAMES[days], (days) => url({ days }))}<br>
Mostrar: ${choices(SIZES, options.top, String, (top) => url({ top }))} por tabla</p>
<div class="cards">${card(total.downloads, "descargas")}${card(total.people, "personas")}${card(total.ips, "IP")}${card(total.providers, "proveedores")}</div>
${missing ? `<p class="alert">Redes sin consultar: ${count(missing)}. Recargue la página para completarlas.</p>` : ""}
${total.anonymous ? `<p class="note">Las descargas anonimizadas (al año, o antes si la persona lo pide) no se cuentan en personas ni en IP.</p>` : ""}
${total.downloads === 0 ? `<div class="box"><p>No hay descargas en este período.</p></div>` : `
<div class="box"><h2>Por libro</h2>${table([["Libro", book], ["Lado A", (r) => r.a, "n"], ["Lado B", (r) => r.b, "n"], downloads, people], books)}</div>
${section("ultimas", "Últimas descargas", [["Fecha (Chile)", (r) => date(r.at)], ["Correo", (r) => r.email], ["Libro", book],
    ["Lado", (r) => r.side.toUpperCase()], ["Versión", (r) => r.version], ["Vía", (r) => VIA[r.via] ?? r.via],
    ["IP de descarga", (r) => r.ip], ["IP del código", (r) => r.code_ip]])}
${section("correo", "Por correo", [["Correo", (r) => r.email], downloads, ips, latest])}
${section("dominio", "Por dominio de correo", [["Dominio", (r) => r.domain], downloads, people])}
${section("proveedor", "Por proveedor", [["Proveedor", providerName], ["País", (r) => (r.asn === null ? null : r.country)], downloads, people, ips])}
${section("rango", "Por rango de IP", [["Rango", (r) => mark(r, r.prefix)], ["Proveedor", providerName], downloads, people, ips])}
${section("ip", "Por IP", [["IP", (r) => mark(r, r.ip)], ["Rango", (r) => r.prefix], downloads, people, latest])}
<p class="note">✓ red autorizada. «${NO_DATA}»: descarga antigua, o red sin consultar o desconocida. El rango y el proveedor son los
actuales, no necesariamente los del día de la descarga; sin respuesta del servicio, el rango es el /24 (IPv6: /48).</p>`}<!--/email_off-->`, true);
}
