// Real range and provider of each network, from the public service of Team Cymru through the DNS of
// Cloudflare. Only the network is sent (152.74.1.0), never the whole IP address.
import { parseIp } from "./access.js";

const DAY = 24 * 60 * 60_000;
const LIFE = 365 * DAY, LIFE_UNKNOWN = 7 * DAY;
// Up to two requests per network; the free plan allows 50 per visit.
const PER_VISIT = 20;

// Also of a range: "152.74.0.0/16" → the first /24.
// "152.74.1.20" → { net: "152.74.1.0/24", name: "0.1.74.152.origin.asn.cymru.com" }; IPv6: /48.
export function networkOf(ip) {
  const [text] = (ip ?? "").split("/");
  const address = parseIp(text);
  if (!address) return null;
  if (address[0] === 32) {
    const [a, b, c] = text.split(".").map(Number);
    return { net: `${a}.${b}.${c}.0/24`, name: `0.${c}.${b}.${a}.origin.asn.cymru.com` };
  }
  const digits = (address[1] >> 80n).toString(16).padStart(12, "0");
  const groups = digits.match(/.{4}/g).map((group) => parseInt(group, 16).toString(16));
  return { net: `${groups.join(":")}::/48`, name: `${[...digits].reverse().join(".")}.origin6.asn.cymru.com` };
}

// Fields of each TXT record; an empty list if the name does not exist. Any failure throws.
async function txt(name) {
  const response = await fetch(`https://cloudflare-dns.com/dns-query?name=${name}&type=TXT`,
    { headers: { Accept: "application/dns-json" }, signal: AbortSignal.timeout(5000) });
  if (!response.ok) throw new Error(`DNS ${response.status}`);
  const { Status, Answer = [] } = await response.json();
  if (Status !== 0 && Status !== 3) throw new Error(`DNS status ${Status}`);
  return Answer.filter((record) => record.type === 16)
    .map((record) => record.data.replace(/" "/g, "").replace(/"/g, "").split("|").map((field) => field.trim()));
}

async function lookup({ net, name }, providers, now) {
  // The most specific range: "23140 | 146.83.8.0/21 | CL | lacnic | 1991-01-28"
  const length = (fields) => Number(fields[1].split("/")[1]);
  const [best] = (await txt(name)).filter((fields) => /^\d+/.test(fields[0]) && /^[0-9a-f:.]+\/\d+$/i.test(fields[1] ?? ""))
    .sort((a, b) => length(b) - length(a));
  if (!best) return { net, prefix: null, asn: null, provider: null, country: null, expires: now + LIFE_UNKNOWN };
  const asn = parseInt(best[0], 10);
  // One request per provider: "11340 | CL | lacnic | 1998-11-09 | AS11340 - Red Universitaria Nacional, CL"
  if (!providers.has(asn)) {
    providers.set(asn, txt(`AS${asn}.asn.cymru.com`).then(([fields]) =>
      fields?.[4]?.replace(/, [A-Z]{2}$/, "").replace(/^\S+ - /, "") || null));
  }
  return { net, prefix: best[1], asn, provider: await providers.get(asn), country: best[2] || null, expires: now + LIFE };
}

// Adds to `known` (net → row of the table networks) what is missing for these addresses, and saves it.
// Returns how many networks are still missing.
export async function completeNetworks(db, known, ips, now) {
  const missing = new Map();
  for (const ip of ips) {
    const network = networkOf(ip);
    if (network && !known.has(network.net)) missing.set(network.net, network);
  }
  const providers = new Map([...known.values()].filter((row) => row.provider).map((row) => [row.asn, row.provider]));
  const answers = await Promise.allSettled([...missing.values()].slice(0, PER_VISIT).map((network) => lookup(network, providers, now)));
  const rows = answers.filter((answer) => answer.status === "fulfilled").map((answer) => answer.value);
  if (rows.length < answers.length) console.error("Networks not found out:", answers.length - rows.length);
  if (rows.length) {
    await db.batch(rows.map((row) => db.prepare(
      "INSERT OR REPLACE INTO networks (net, prefix, asn, provider, country, expires) VALUES (?, ?, ?, ?, ?, ?)")
      .bind(row.net, row.prefix, row.asn, row.provider, row.country, row.expires)));
  }
  for (const row of rows) known.set(row.net, row);
  return missing.size - rows.length;
}
