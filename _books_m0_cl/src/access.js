// Who may download: network, domain or list.
import { DOMAINS, NETWORKS } from "./allowed.js";

// "146.83.1.2" → [32, 2454913282n]; IPv6 → [128, …]; anything else → null.
export function parseIp(text) {
  if (/^\d{1,3}(\.\d{1,3}){3}$/.test(text)) {
    const parts = text.split(".").map(Number);
    if (parts.some((n) => n > 255)) return null;
    return [32, parts.reduce((value, n) => (value << 8n) | BigInt(n), 0n)];
  }
  if (!/^[0-9a-f:]+$/i.test(text) || !text.includes(":")) return null;
  const halves = text.split("::");
  if (halves.length > 2) return null;
  const [head, tail] = halves.map((half) => (half ? half.split(":") : []));
  const missing = 8 - head.length - (tail?.length ?? 0);
  if (tail ? missing < 1 : missing !== 0) return null;
  const groups = tail ? [...head, ...Array(missing).fill("0"), ...tail] : head;
  if (groups.some((group) => !/^[0-9a-f]{1,4}$/i.test(group))) return null;
  return [128, groups.reduce((value, group) => (value << 16n) | BigInt(`0x${group}`), 0n)];
}

// Name of the authorized network of this address, or null.
export function networkName(ip, networks = NETWORKS) {
  const address = parseIp(ip ?? "");
  if (!address) return null;
  const found = networks.find(([network]) => {
    const [base, length] = network.split("/");
    const [bits, value] = parseIp(base);
    const shift = BigInt(bits - Number(length));
    return bits === address[0] && value >> shift === address[1] >> shift;
  });
  return found ? found[1] : null;
}
export const inNetwork = (ip, networks) => networkName(ip, networks) !== null;

// Lower case, or null if it is not an address this service accepts (printable ASCII only).
export function cleanEmail(text) {
  const email = String(text ?? "").trim().toLowerCase();
  const valid = /^[a-z0-9.!#$%&'*+/=?^_`{|}~-]{1,64}@([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z]{2,}$/;
  return email.length <= 254 && valid.test(email) ? email : null;
}

export function inDomain(email, domains = DOMAINS) {
  const host = email.slice(email.lastIndexOf("@") + 1);
  return domains.some(([domain]) => host === domain || host.endsWith(`.${domain}`));
}

export async function isAdmin(db, email) {
  return await db.prepare("SELECT 1 FROM admin_emails WHERE email = ?").bind(email).first() !== null;
}

// "ip", "domain", "list", "admin" (only sees /admin, does not download) or null.
export async function authorize(db, ip, email) {
  if (inNetwork(ip)) return "ip";
  if (inDomain(email)) return "domain";
  const row = await db.prepare("SELECT 1 FROM allowed_emails WHERE email = ?").bind(email).first();
  if (row) return "list";
  return await isAdmin(db, email) ? "admin" : null;
}
