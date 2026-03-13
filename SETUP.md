# Thyro Toertochten PWA – Installatiegids

## Overzicht van de architectuur

```
Browser (PWA)
    │
    ├──► Supabase         (database: inschrijvingen opslaan + live updates)
    │
    └──► Netlify          (hosting van de app + serverless function)
              │
              └──► Resend (e-mailverzending vanuit toercom@thyro.nl)
```

**Kosten:** alles gratis voor een vereniging van deze omvang.
- Supabase gratis tier: 500 MB opslag, onbeperkt lezen
- Resend gratis tier: 100 e-mails per dag, 3.000 per maand
- Netlify gratis tier: onbeperkte hosting, 125.000 function-aanroepen/maand

---

## Stap 1 – Supabase database opzetten (5 minuten)

1. Ga naar **https://supabase.com** en maak een gratis account aan.

2. Klik op **"New project"** en vul in:
   - **Name:** `thyro-toertochten`
   - **Database Password:** verzin een sterk wachtwoord (sla op!)
   - **Region:** `West EU (Ireland)` – dichtst bij Nederland

3. Wacht ~2 minuten tot het project klaar is.

4. Ga naar **SQL Editor** (linkerzijbalk) en plak de volledige inhoud van
   `supabase-setup.sql` in het venster. Klik **Run**.

5. Noteer de volgende waarden (via **Project Settings → API**):
   - **Project URL** – ziet eruit als `https://xxxxxxxxxxxx.supabase.co`
   - **anon public key** – begint met `eyJ...`

---

## Stap 2 – Resend e-mail instellen (10 minuten)

1. Ga naar **https://resend.com** en maak een gratis account aan.

2. Ga naar **Domains → Add Domain** en voer `thyro.nl` in.

3. Resend geeft je een aantal DNS-records die je moet toevoegen bij
   de DNS-beheerder van thyro.nl (bijv. TransIP, Antagonist, Cloudflare):

   | Type  | Naam                     | Waarde                    |
   |-------|--------------------------|---------------------------|
   | TXT   | `resend._domainkey`      | (gegeven door Resend)     |
   | TXT   | `@` of leeg              | `v=spf1 include:...`      |
   | MX    | (optioneel voor ontvangst) | —                       |

   ⚠️ DNS-wijzigingen kunnen 15 minuten tot 24 uur duren.

4. Zodra het domein **geverifieerd** is (groen vinkje), ga naar
   **API Keys → Create API Key**:
   - Name: `thyro-toertochten`
   - Permission: **Sending access**

5. Kopieer de sleutel (begint met `re_`). Je ziet deze maar één keer!

---

## Stap 3 – App-bestanden aanpassen (2 minuten)

Open `public/index.html` en vervang bovenaan in het script-blok:

```javascript
const SUPABASE_URL   = 'VERVANG_MET_JOUW_SUPABASE_URL';
const SUPABASE_ANON  = 'VERVANG_MET_JOUW_SUPABASE_ANON_KEY';
const ADMIN_PASSWORD = 'toercom2026';  // kies een eigen wachtwoord
```

Vervang met de waarden uit Stap 1 en kies een eigen beheerderswachtwoord.

---

## Stap 4 – Deployen naar Netlify (5 minuten)

### Optie A: via drag & drop (eenvoudigst)

1. Ga naar **https://netlify.com** en maak een gratis account aan.

2. Sleep de **hele map** `thyro-toertochten/` naar het uploadvenster op
   de Netlify dashboard-startpagina.

3. Netlify geeft je een willekeurige URL zoals `https://amazing-newton-12345.netlify.app`.
   Je kunt dit later wijzigen naar bijv. `https://toertochten.thyro.nl`
   (via **Domain Settings → Add custom domain**).

### Optie B: via GitHub (aanbevolen, voor automatische updates)

1. Maak een privé-repository aan op GitHub en upload de projectmap.
2. Verbind het GitHub-repo in Netlify via **"Import from Git"**.
3. Build command: *(leeg laten)*  |  Publish directory: `public`

---

## Stap 5 – Omgevingsvariabelen instellen in Netlify (2 minuten)

Ga in Netlify naar **Site settings → Environment variables** en voeg toe:

| Naam               | Waarde                              |
|--------------------|-------------------------------------|
| `RESEND_API_KEY`   | `re_xxxxxxxxxxxxxxxxxxxxxxxx`       |
| `SUPABASE_URL`     | `https://xxxx.supabase.co`          |
| `SUPABASE_ANON`    | `eyJhbGciOiJIUzI1NiIsInR5cCI6...`   |
| `ADMIN_PASSWORD`   | `jouw_gekozen_wachtwoord`           |

Klik na het toevoegen op **"Trigger deploy"** om de site opnieuw te bouwen.

---

## Stap 6 – Testen

1. Open de Netlify-URL in je browser.
2. Schrijf een testpersoon in en controleer:
   - De naam verschijnt direct in de lijst ✓
   - Er arriveert een bevestigingsmail ✓
   - `toercom@thyro.nl` ontvangt een BCC-kopie ✓
3. Klik onderaan op **"Toercommissie – bekijk inschrijvingen"** en log in.

---

## Aangepast domein instellen (optioneel)

Om de app bereikbaar te maken op `toertochten.thyro.nl`:

1. Ga in Netlify naar **Domain settings → Add domain**.
2. Voer `toertochten.thyro.nl` in.
3. Voeg bij je DNS-provider een CNAME-record toe:
   - Naam: `toertochten`
   - Waarde: `amazing-newton-12345.netlify.app`

---

## Structuur van de projectmap

```
thyro-toertochten/
├── public/
│   ├── index.html          ← De PWA (alles-in-één)
│   ├── manifest.json       ← PWA manifest
│   ├── sw.js               ← Service worker (offline support)
│   └── icons/
│       ├── icon-192.png    ← Zelf aan te maken (zie hieronder)
│       └── icon-512.png
├── netlify/
│   └── functions/
│       └── send-mail.js    ← Serverless function voor e-mail
├── netlify.toml            ← Netlify configuratie
├── supabase-setup.sql      ← Database setup script
└── SETUP.md                ← Dit bestand
```

### App-iconen aanmaken

Voor de iconen (nodig voor "installeer als app" op telefoon):
1. Gebruik een Thyro-logo afbeelding
2. Ga naar **https://realfavicongenerator.net** of **https://maskable.app**
3. Upload het logo en download de 192×192 en 512×512 PNG-varianten
4. Sla op als `public/icons/icon-192.png` en `public/icons/icon-512.png`

---

## Beheer door de toercommissie

- **Inschrijvingen bekijken:** klik "Toercommissie" onderaan de pagina
- **CSV exporteren:** na inloggen, klik "↓ Exporteer CSV"
- **Inschrijvingen resetten** voor een nieuw seizoen:
  - Log in op supabase.com → Table Editor → `inschrijvingen`
  - Selecteer alle rijen → Delete

## Vragen of hulp nodig?

Neem contact op via de toercommissie: toercom@thyro.nl
