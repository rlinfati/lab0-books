// Codes and session cookies, signed with SESSION_SECRET (HMAC-SHA-256).
const encoder = new TextEncoder();
const base64url = (bytes) =>
  btoa(String.fromCharCode(...new Uint8Array(bytes))).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");

export async function sign(secret, text) {
  if (!secret) throw new Error("SESSION_SECRET is not set");
  const key = await crypto.subtle.importKey("raw", encoder.encode(secret), { name: "HMAC", hash: "SHA-256" }, false, ["sign"]);
  return base64url(await crypto.subtle.sign("HMAC", key, encoder.encode(text)));
}

export function sameText(a, b) {
  let difference = a.length ^ b.length;
  for (let i = 0; i < Math.min(a.length, b.length); i++) difference |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return difference === 0;
}

// Six digits, uniform.
export function randomCode() {
  const values = new Uint32Array(1);
  do crypto.getRandomValues(values); while (values[0] >= 4294000000);
  return String(values[0] % 1000000).padStart(6, "0");
}

// "<payload>.<signature>"; the payload is ASCII JSON (addresses are ASCII, see cleanEmail).
export async function createSession(secret, email, via, codeIp, expires) {
  const payload = base64url(encoder.encode(JSON.stringify({ email, via, codeIp, expires })));
  return `${payload}.${await sign(secret, `session:${payload}`)}`;
}

export async function readSession(secret, token, now) {
  const [payload, signature] = (token ?? "").split(".");
  if (!payload || !signature || !sameText(signature, await sign(secret, `session:${payload}`))) return null;
  const session = JSON.parse(atob(payload.replace(/-/g, "+").replace(/_/g, "/")));
  return session.expires > now ? session : null;
}
