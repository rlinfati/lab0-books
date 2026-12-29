// Footer mark. site/release.py reserves `length` bytes in each PDF for the content stream of a
// footer shared by all pages except the covers; the service writes this text there.

// Helvetica widths (1/1000 of the size), characters 32 to 126.
const W = [278,278,355,556,556,889,667,191,333,333,389,584,278,333,278,278,556,556,556,556,556,556,556,556,556,556,278,278,584,584,584,556,1015,667,667,722,722,667,611,778,722,278,500,667,556,833,722,778,667,778,722,667,611,722,667,944,667,667,611,278,278,278,469,556,333,556,556,500,556,556,278,556,556,222,222,500,222,833,556,556,556,556,333,500,278,556,500,722,500,500,500,334,260,334,584];
const SIZE = 8, MAX = 540, PAGE = 612;
const width = (s) => { let w = 0; for (const c of s) w += W[c.charCodeAt(0) - 32] ?? 278; return w * SIZE / 1000; };
const hex = (s) => { let h = ""; for (const c of s) h += c.charCodeAt(0).toString(16).padStart(2, "0"); return h; };
const line = (s, y) => `1 0 0 1 ${((PAGE - width(s)) / 2).toFixed(2)} ${y} Tm <${hex(s)}> Tj\n`;

// A PDF content stream of exactly `length` bytes.
export function markBytes(email, ip, date, length) {
  if (!/^[\x21-\x7e]+$/.test(email)) throw new Error("email must be printable ASCII");
  if (!/^[0-9a-f:.]+$/i.test(ip)) throw new Error("invalid IP address");
  const end = ` \xb7 IP ${ip}`; // always whole: only a very long e-mail address is cut
  let first = `Descargado por ${email}`;
  if (width(first + end) > MAX) {
    while (width(first + "..." + end) > MAX) first = first.slice(0, -1);
    first += "...";
  }
  const text = `BT\n0 g\n/F ${SIZE} Tf\n${line(first + end, 28)}${line(`Fecha de descarga: ${date} \xb7 Licencia CC BY-NC-SA 4.0`, 18)}ET\n`;
  if (text.length > length) throw new Error("mark too long");
  return new TextEncoder().encode(text.padEnd(length - 1) + "\n");
}
