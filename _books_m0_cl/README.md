# PDF download service: `books.m0.cl`

Cloudflare Worker that delivers sides A and B after verifying an e-mail address, with that address,
the IP address and the date in the footer of every page except the covers. Code and documentation are in English;
the pages and the e-mail that readers see are in Spanish.

## Who can download

Everyone types a 6-digit code received by e-mail:

- from an authorized network, any address works;
- from any other network, the address must belong to an authorized domain or be on the e-mail list.

## Changing the lists

One entry per line, always downwards.

- **Networks and domains:** `src/allowed.js`, with the name and, for domains, the category that readers see; once the service is enabled, pushing to `master`
  publishes the change.
- **Single addresses:** in the Cloudflare dashboard, D1 → `lab0-books` → Console:

```sql
INSERT INTO allowed_emails VALUES
  ('person1@example.com'),
  ('person2@example.com');

DELETE FROM allowed_emails WHERE email = 'person1@example.com';
```

## Administration page

<https://books.m0.cl/admin> shows, read only, the latest downloads and the figures by book, address,
domain, provider, IP range and IP address. It asks for the same 6-digit code. Who can see it:

```sql
INSERT INTO admin_emails VALUES
  ('person1@example.com');

DELETE FROM admin_emails WHERE email = 'person1@example.com';
```

This does not authorize downloads: an administrator downloads only from an authorized network, with an
authorized domain or on the e-mail list, like everyone else. Removing an address takes effect at once.

The range and the provider come from Team Cymru through the DNS of Cloudflare, which receive only the
network (`152.74.1.0`). They are kept for 365 days in the table `networks`, and up to 20 new networks are
looked up per visit. `DELETE FROM networks;` updates everything.

## Download log

In the same console (times are UTC):

```sql
SELECT * FROM downloads ORDER BY id DESC LIMIT 100;

SELECT book, side, count(*) AS downloads, count(DISTINCT email) AS people
FROM downloads
GROUP BY book, side;

-- code_ip: where the code was requested; ip: where the PDF was downloaded
SELECT ip, count(*) AS downloads, count(DISTINCT email) AS people
FROM downloads
GROUP BY ip
ORDER BY downloads DESC;

-- After one year the daily cron keeps only the domain, the range of the network and the day
SELECT * FROM downloads WHERE email LIKE '@%';
```

## Privacy

The page `/privacidad` (in `src/pages.js`) is the policy that readers accept; its version is the git tag of
the PDF in R2, and the table `consents` keeps who accepted which one. After changing that page, publish a
new tag: until then, the new text has the previous version.

In `/mis-datos`, linked only from that page, anyone sees what is saved about their address and anonymizes it
without waiting for the year; the lists of authorized addresses and administrators do not change. Answer
with that link whoever asks for it by e-mail: the law gives **2 business days** (Ley 19.628, article 16).

## Files

- `src/index.js`: pages, codes, session and download.
- `src/access.js`: network, domain and list checks.
- `src/allowed.js`: the networks and domains.
- `src/admin.js`: the figures of `/admin`.
- `src/anonymize.js`: anonymization, after one year or when the person asks for it.
- `src/networks.js`: range and provider of each network.
- `src/mark.js`: the footer with the e-mail address, the IP address and the date.
- `src/crypto.js`: signatures of codes and sessions.
- `src/pages.js`: the pages, in Spanish.
- `src/mail.js`: the e-mail with the code, in Spanish.
- `schema.sql`: D1 tables.
- `wrangler.jsonc`: Worker configuration.
- `test/`: tests (`node --test`; GitHub Actions runs them before deploying).

`site/release.py` leaves an empty footer of fixed length in each PDF and writes its position to
`current.json`; `quarto-release.yml` uploads everything to the private R2 bucket. On download, the
service only replaces those bytes, which is why it should fit in the free plan.

To run it locally, put `SESSION_SECRET`, `RESEND_API_KEY` and `LOCAL=1` in `.dev.vars` (ignored by
git) and use `npx wrangler dev`.

## Setup (once)

**Cloudflare**, in the account that has `m0.cl`:

1. Copy the Account ID.
2. R2: enable the subscription and create the private bucket `lab0-books-pdf`.
3. D1: create the database `lab0-books` and put its Database ID in `wrangler.jsonc`.
4. API Tokens: template "Edit Cloudflare Workers" plus the account permission "D1: Edit", limited to
   this account and the zone `m0.cl`.
5. Do not create the DNS record `books`: the deploy creates it.

**Resend**: add the domain `books.m0.cl`, add its DNS records by hand in Cloudflare and create a
send-only API key for that domain.

**GitHub**, Settings → Secrets and variables → Actions:

- `CLOUDFLARE_ACCOUNT_ID`
- `CLOUDFLARE_API_TOKEN`
- `RESEND_API_KEY`
- `SESSION_SECRET` (the output of `openssl rand -hex 32`)

## First deploy

Push the tag first (`git push origin v<version>`) and wait for `release`, which uploads the PDF to
R2; then push `master`, which deploys the service. Without PDF in R2, the page says that there are
no books yet.

To disable the service: comment out `push` in `.github/workflows/books-m0-cl.yml`, set
`DOWNLOADS_OPEN = False` in `site/publish.py` (website buttons and release notes) and change the
link in the repository `README.md`. This does not remove the deployed Worker.
