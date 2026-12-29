// Downloads that no longer identify anyone: the e-mail address keeps only its domain, the IP addresses
// become the range of their network, and the date loses the time. Daily for those older than one year,
// and before that when the person asks for it in /mis-datos.
import { completeNetworks, networkOf } from "./networks.js";

const DAY = 24 * 60 * 60_000;
export const KEPT_DAYS = 365;
const SESSION_DAYS = 7;

// `which`: SQL condition with one value. `others`: statements of the same transaction.
async function anonymize(db, which, value, others, now) {
  const [addresses, saved] = (await db.batch([
    db.prepare(`SELECT ip FROM downloads WHERE ${which} AND ip IS NOT NULL
      UNION SELECT code_ip FROM downloads WHERE ${which} AND code_ip IS NOT NULL`).bind(value, value),
    db.prepare("SELECT * FROM networks WHERE expires > ?").bind(now),
  ])).map((answer) => answer.results);
  const ips = addresses.map((row) => row.ip);
  const known = new Map(saved.map((row) => [row.net, row]));
  await completeNetworks(db, known, ips, now);
  await db.batch([
    ...ips.flatMap((ip) => {
      const net = networkOf(ip)?.net ?? null;
      const range = known.get(net)?.prefix ?? net; // without an answer, the /24 (IPv6: /48)
      return ["ip", "code_ip"].map((column) =>
        db.prepare(`UPDATE downloads SET ${column} = ? WHERE ${column} = ? AND ${which}`).bind(range, ip, value));
    }),
    db.prepare(`UPDATE downloads SET email = substr(email, instr(email, '@')), at = substr(at, 1, 10) WHERE ${which}`).bind(value),
    ...others,
  ]);
}

export const anonymizeOld = (db, now) =>
  anonymize(db, "at < ? AND email NOT LIKE '@%'", new Date(now - KEPT_DAYS * DAY).toISOString(), [
    db.prepare("DELETE FROM consents WHERE at < ?").bind(new Date(now - (KEPT_DAYS + SESSION_DAYS) * DAY).toISOString()),
  ], now);

// Without consent, the open sessions of this address stop working (src/index.js). The lists
// allowed_emails and admin_emails do not change.
export const anonymizePerson = (db, email, now) =>
  anonymize(db, "email = ?", email, [
    db.prepare("DELETE FROM consents WHERE email = ?").bind(email),
    db.prepare("DELETE FROM codes WHERE email = ?").bind(email),
  ], now);
