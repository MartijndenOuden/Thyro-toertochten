-- ══════════════════════════════════════════════════════════════
-- Thyro Toertochten – Supabase database setup
-- Voer dit uit in de Supabase SQL Editor (supabase.com/dashboard)
-- ══════════════════════════════════════════════════════════════

-- 1. Maak de inschrijvingen tabel aan
CREATE TABLE IF NOT EXISTS inschrijvingen (
  id              uuid          PRIMARY KEY DEFAULT gen_random_uuid(),
  naam            text          NOT NULL,
  email           text          NOT NULL,
  telefoon        text          NOT NULL,
  ingeschreven_op timestamptz   NOT NULL DEFAULT now()
);

-- 2. Index voor snelle sortering op datum
CREATE INDEX IF NOT EXISTS idx_inschrijvingen_datum
  ON inschrijvingen (ingeschreven_op ASC);

-- 3. Row Level Security inschakelen
ALTER TABLE inschrijvingen ENABLE ROW LEVEL SECURITY;

-- 4. Iedereen mag een nieuwe inschrijving toevoegen (INSERT)
--    maar niemand mag direct lezen via de publieke API
--    (de app leest alleen naam + datum, niet e-mail/telefoon)
CREATE POLICY "Iedereen mag inschrijven"
  ON inschrijvingen
  FOR INSERT
  TO anon
  WITH CHECK (true);

-- 5. Publiek lezen: alleen naam en datum (geen e-mail/telefoon)
--    We lossen dit op met een view die alleen veilige kolommen toont
CREATE OR REPLACE VIEW publieke_inschrijvingen AS
  SELECT id, naam, ingeschreven_op
  FROM inschrijvingen
  ORDER BY ingeschreven_op ASC;

-- Geef anonieme gebruikers alleen toegang tot de view
GRANT SELECT ON publieke_inschrijvingen TO anon;

-- 6. De volledige tabel is alleen leesbaar via de service_role key
--    (die je uitsluitend in Netlify Functions gebruikt, nooit in de browser)

-- ── Optioneel: testdata ───────────────────────────────────────
-- INSERT INTO inschrijvingen (naam, email, telefoon) VALUES
--   ('Jan de Vries',   'jan@voorbeeld.nl',   '06-11111111'),
--   ('Marie Jansen',   'marie@voorbeeld.nl', '06-22222222'),
--   ('Peter van Dam',  'peter@voorbeeld.nl', '06-33333333');
