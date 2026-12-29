// The e-mail with the code, in Spanish. Inline styles and tables (what mail programs support) and
// no images or links to follow. The code has no real spaces, so that it is copied as 6 digits.
const SERIES = "Colección de Libros de Investigación Operativa";
const FONT = "font-family:Arial,Helvetica,sans-serif";

export function codeMail(code) {
  return {
    subject: `${code} es su código de descarga`,
    text: `Su código para descargar los libros es ${code}

Escríbalo en la página donde lo pidió. Vence en 10 minutos y sirve una sola vez.

¿No lo pidió? Ignore este mensaje: nadie puede descargar con su correo sin este código.
¿Problemas? Responda este correo.

${SERIES}
Rodrigo Linfati · books.m0.cl
`,
    html: `<!doctype html>
<html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"></head>
<body style="margin:0;padding:0;background:#F6F8FA">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#F6F8FA"><tr><td align="center" style="padding:24px 12px">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:480px;background:#FFFFFF;border:1px solid #DCE3E8">
<tr><td style="background:#17354A;border-bottom:5px solid #D76A35;padding:18px 24px;${FONT};font-size:14px;font-weight:bold;color:#FFFFFF">${SERIES}</td></tr>
<tr><td style="padding:24px;${FONT};font-size:16px;line-height:1.5;color:#1E2A33">
<p style="margin:0 0 16px">Su código para descargar los libros:</p>
<p style="margin:0 0 16px;padding:16px 0;background:#F6F8FA;border:1px solid #DCE3E8;text-align:center;font-size:34px;line-height:1.2;font-weight:bold;letter-spacing:6px;color:#17354A">${code}</p>
<p style="margin:0 0 16px">Escríbalo en la página donde lo pidió. Vence en <b>10 minutos</b> y sirve una sola vez.</p>
<p style="margin:0;font-size:14px;color:#5B6B77">¿No lo pidió? Ignore este mensaje: nadie puede descargar con su correo sin este código.</p>
</td></tr>
<tr><td style="border-top:1px solid #DCE3E8;padding:14px 24px;${FONT};font-size:13px;line-height:1.5;color:#5B6B77">¿Problemas? Responda este correo.<br>Rodrigo Linfati · books.m0.cl</td></tr>
</table></td></tr></table></body></html>
`,
  };
}
