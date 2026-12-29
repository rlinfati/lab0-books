-- Tables of the D1 database lab0-books. Safe to run on every deploy.

-- Download log. After one year, or before if the person asks (src/anonymize.js): email '@ubiobio.cl', at '2027-03-01' and the IP
-- addresses replaced by the range of their network, '152.74.0.0/16'.
CREATE TABLE IF NOT EXISTS downloads (
  id INTEGER PRIMARY KEY,
  at TEXT NOT NULL,       -- UTC, 2027-03-01T12:34:56.789Z
  email TEXT NOT NULL,
  book TEXT NOT NULL,
  side TEXT NOT NULL,     -- a, b
  version TEXT NOT NULL,
  via TEXT NOT NULL,      -- ip, domain, list
  -- NULL in downloads older than these columns
  code_ip TEXT,           -- where the code was requested: the one that `via` checked
  ip TEXT                 -- where the PDF was downloaded: the one in its footer
);

-- Single authorized addresses: INSERT INTO allowed_emails VALUES ('person@example.com');
CREATE TABLE IF NOT EXISTS allowed_emails (email TEXT PRIMARY KEY COLLATE NOCASE) WITHOUT ROWID;

-- Who can see /admin. It does not authorize downloads.
CREATE TABLE IF NOT EXISTS admin_emails (email TEXT PRIMARY KEY COLLATE NOCASE) WITHOUT ROWID;

-- The page /admin reads the log by period.
CREATE INDEX IF NOT EXISTS downloads_at ON downloads (at);

-- Real range and provider of each network (src/networks.js); NULL if unknown. It fills itself again:
-- DELETE FROM networks; updates everything.
CREATE TABLE IF NOT EXISTS networks (
  net TEXT PRIMARY KEY,   -- 152.74.1.0/24; IPv6: /48
  prefix TEXT,            -- 152.74.0.0/16
  asn INTEGER,            -- 11340
  provider TEXT,          -- Red Universitaria Nacional
  country TEXT,           -- CL
  expires INTEGER NOT NULL
) WITHOUT ROWID;

-- Proof of consent: who accepted the privacy page, when and which version (the git tag). Deleted
-- after one year and the 7 days of a session. Without it, a session is not valid.
CREATE TABLE IF NOT EXISTS consents (
  id INTEGER PRIMARY KEY,
  at TEXT NOT NULL,
  email TEXT NOT NULL,
  version TEXT NOT NULL
);

-- Temporary data, deleted by the daily cron once expired (expires: milliseconds).
CREATE TABLE IF NOT EXISTS codes (
  email TEXT PRIMARY KEY,
  hash TEXT NOT NULL,
  via TEXT NOT NULL,
  ip TEXT,
  expires INTEGER NOT NULL,
  attempts INTEGER NOT NULL DEFAULT 0
) WITHOUT ROWID;
CREATE TABLE IF NOT EXISTS limits (
  key TEXT PRIMARY KEY,
  count INTEGER NOT NULL,
  expires INTEGER NOT NULL
) WITHOUT ROWID;
