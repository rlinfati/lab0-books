// Figures of the page /admin. Read only, except for the cache of networks.
import { inNetwork } from "./access.js";
import { completeNetworks, networkOf } from "./networks.js";

export const PERIODS = [7, 30, 365, 0]; // days; 0: everything
export const SIZES = [10, 20, 50, 100];
export const TABLES = ["ultimas", "correo", "dominio", "proveedor", "rango", "ip"];
const DAY = 24 * 60 * 60_000;

// Only numbers in the URL: /admin?dias=30&top=20&correo=2. Anything else becomes the default.
export function readOptions(params) {
  const choice = (name, values, normal) => values.find((value) => String(value) === params.get(name)) ?? normal;
  const number = (name) => (/^[1-9]\d{0,6}$/.test(params.get(name) ?? "") ? Number(params.get(name)) : 1);
  return {
    days: choice("dias", PERIODS, 30),
    top: choice("top", SIZES, 20),
    pages: Object.fromEntries(TABLES.map((table) => [table, number(table)])),
  };
}

// After one year (src/anonymize.js) the address is '@ubiobio.cl' and the IP address, a range: they count
// as downloads, but not as people or IP addresses.
const PEOPLE = "count(DISTINCT CASE WHEN email NOT LIKE '@%' THEN email END) AS people";
const IPS = "count(DISTINCT CASE WHEN ip NOT LIKE '%/%' THEN ip END) AS ips";
const authorized = (ip) => inNetwork(ip?.split("/")[0]);
const DOMAIN = "substr(email, instr(email, '@') + 1)";

// Groups the rows (ip, email, downloads) by what `describe` returns: { key, ... }.
function group(rows, describe) {
  const groups = new Map();
  for (const row of rows) {
    const found = describe(row.ip);
    if (!groups.has(found.key)) groups.set(found.key, { ...found, downloads: 0, emails: new Set(), addresses: new Set(), network: false });
    const item = groups.get(found.key);
    item.downloads += row.downloads;
    if (!row.email.startsWith("@")) item.emails.add(row.email);
    if (row.ip && !row.ip.includes("/")) item.addresses.add(row.ip);
    item.network ||= authorized(row.ip);
  }
  return [...groups.values()]
    .map(({ emails, addresses, ...item }) => ({ ...item, people: emails.size, ips: addresses.size }))
    .sort((a, b) => b.downloads - a.downloads || (String(a.key) < String(b.key) ? -1 : 1));
}

export async function readFigures(db, options, now) {
  const since = options.days ? new Date(now - options.days * DAY).toISOString() : "";
  const select = (sql, ...values) => db.prepare(sql).bind(since, ...values);
  const [totals, books, pairs, saved] = (await db.batch([
    select(`SELECT count(*) AS downloads, ${PEOPLE}, ${IPS},
      count(DISTINCT ifnull(ip, '')) AS ipRows, count(DISTINCT email) AS emailRows,
      sum(email LIKE '@%') AS anonymous, count(DISTINCT ${DOMAIN}) AS domains FROM downloads WHERE at >= ?`),
    select(`SELECT book, sum(side = 'a') AS a, sum(side = 'b') AS b, count(*) AS downloads, ${PEOPLE}
      FROM downloads WHERE at >= ? GROUP BY book ORDER BY downloads DESC, book`),
    select("SELECT ip, email, count(*) AS downloads FROM downloads WHERE at >= ? GROUP BY ip, email"),
    db.prepare("SELECT * FROM networks WHERE expires > ?").bind(now),
  ])).map((answer) => answer.results);
  const total = totals[0];

  const known = new Map(saved.map((row) => [row.net, row]));
  const missing = await completeNetworks(db, known, pairs.map((row) => row.ip), now);
  // Without an answer, the range is the /24 (IPv6: /48).
  const networkFor = (ip) => {
    const net = networkOf(ip)?.net ?? null;
    const row = known.get(net);
    return { prefix: ip?.includes("/") ? ip : row?.prefix ?? net, asn: row?.asn ?? null, provider: row?.provider ?? null, country: row?.country ?? null };
  };
  const providers = group(pairs, (ip) => { const n = networkFor(ip); return { ...n, key: n.asn }; });
  const ranges = group(pairs, (ip) => { const n = networkFor(ip); return { ...n, key: n.prefix }; });

  const counts = {
    ultimas: total.downloads, correo: total.emailRows, dominio: total.domains,
    proveedor: providers.length, rango: ranges.length, ip: total.ipRows,
  };
  // A page past the end becomes the last one.
  const tables = Object.fromEntries(TABLES.map((name) => {
    const last = Math.max(1, Math.ceil(counts[name] / options.top));
    const current = Math.min(options.pages[name], last);
    return [name, { count: counts[name], page: current, last, offset: (current - 1) * options.top }];
  }));
  const LIMIT = "LIMIT ? OFFSET ?";
  const [latest, emails, domains, ips] = (await db.batch([
    select(`SELECT * FROM downloads WHERE at >= ? ORDER BY id DESC ${LIMIT}`, options.top, tables.ultimas.offset),
    select(`SELECT email, count(*) AS downloads, ${IPS}, max(at) AS latest FROM downloads
      WHERE at >= ? GROUP BY email ORDER BY downloads DESC, email ${LIMIT}`, options.top, tables.correo.offset),
    select(`SELECT ${DOMAIN} AS domain, count(*) AS downloads, ${PEOPLE} FROM downloads
      WHERE at >= ? GROUP BY domain ORDER BY downloads DESC, domain ${LIMIT}`, options.top, tables.dominio.offset),
    select(`SELECT ip, count(*) AS downloads, ${PEOPLE}, max(at) AS latest FROM downloads
      WHERE at >= ? GROUP BY ip ORDER BY downloads DESC, ip ${LIMIT}`, options.top, tables.ip.offset),
  ])).map((answer) => answer.results);
  tables.ultimas.rows = latest;
  tables.correo.rows = emails;
  tables.dominio.rows = domains;
  tables.proveedor.rows = providers.slice(tables.proveedor.offset, tables.proveedor.offset + options.top);
  tables.rango.rows = ranges.slice(tables.rango.offset, tables.rango.offset + options.top);
  tables.ip.rows = ips.map((row) => ({ ...row, prefix: networkFor(row.ip).prefix, network: authorized(row.ip) }));
  return { total: { ...total, providers: providers.filter((item) => item.asn !== null).length }, books, tables, missing };
}
