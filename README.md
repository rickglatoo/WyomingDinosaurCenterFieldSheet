# WDC Field Collection App

A progressive web app (PWA) for field specimen collection at the **Wyoming Dinosaur Center**. Built for iPad and iPhone, works offline in the field, and syncs to a cloud database when connectivity is available.

![WDC Field App](WDC_fieldApp.png)

---

## Overview

Field teams use this app to log paleontological specimens at the moment of discovery. Every record follows the [Darwin Core](https://dwc.tdwg.org/) standard with the [PaleoContext extension](https://tdwg.github.io/paleo/), making WDC data compatible with iDigBio, GBIF, and the Paleobiology Database without transformation.

---

## Features

- **Offline-first** — works with no connectivity; syncs automatically when back in range
- **Darwin Core aligned** — all fields map directly to DwC / PaleoContext terms
- **Chain of custody** — every specimen gets an immutable custody event log from discovery onward
- **GPS + compass capture** — tap to fill coordinates and specimen orientation from device sensors
- **Photo management** — capture or pick photos, stored in Supabase Storage under `{site}/{specimen}/`
- **Role-based access** — intern, staff, registrar, management, researcher, and admin roles in the live schema
- **Radial map points** — up to 4 reference point measurements (A–D) per specimen
- **Auto catalog numbers** — format `{SITE}-{YYYY}-{###}`, scans existing records to prevent duplicates

---

## Tech Stack

| Layer | Service |
|-------|---------|
| Database & Auth | [Supabase](https://supabase.com) (PostgreSQL + Auth + Storage) |
| Hosting | [GitHub Pages](https://pages.github.com) |
| Standards | Darwin Core · PaleoContext Extension |
| Runtime | Vanilla JS PWA; Node.js tooling packages deployments |

---

## Project Structure

```
wdc-field/
├── index.html              # App UI, field forms, auth and offline sync
├── config.js               # Public production configuration
├── runtime-config.js       # Environment validation and storage isolation
├── sw.js                   # Scoped offline caching
├── manifest.json           # Installed PWA metadata
├── supabase-schema.sql     # Fresh-database setup schema
├── supabase/migrations/    # Versioned database migrations
├── scripts/build.mjs       # Production/staging static builds
├── test/                   # Environment and cache isolation tests
├── .github/workflows/      # Checks, Pages deployment and staging migrations
└── STAGING.md              # Setup, acceptance tests and release process
```

---

## Database Schema

The schema lives in `supabase-schema.sql`, captured from production on 2026-11-30. The five original field tables are:

| Table | DwC Class | Description |
|-------|-----------|-------------|
| `profiles` | — | Users and roles |
| `locations` | Location | Dig sites |
| `occurrences` | Occurrence + Event + Taxon + GeologicContext | Specimen records |
| `custody_events` | — | Immutable chain-of-custody log |
| `media` | associatedMedia | Photos and files |

The live schema also includes `audit_log`, `intake_jobs`, `formations`, `taxa`, `elements`, `vocabularies`, and `genera` (12 tables total), plus the private `media` and `intake` buckets. See `supabase-schema.sql` for exact field definitions.

---

## Setup

### 1. Database

1. Create a [Supabase](https://supabase.com) project
2. For a **new, empty database only**, apply the migration in `supabase/migrations`, or run `supabase-schema.sql` once through SQL Editor. Do not apply the initial schema to an existing production database.
3. Go to **Authentication → Users → Add user** and create your account
4. Promote yourself to admin:
   ```sql
   update profiles set role = 'admin'::user_role
   where email = 'your@email.com';
   ```

### 2. App configuration

Public production settings live in `config.js`. Never put a service-role or secret key in browser code. Staging uses a separate Supabase project; its config is generated at build time and has no production fallback.

### 3. Staging and deployment

See [STAGING.md](STAGING.md) for the GitHub Pages `/staging/` setup, Supabase provisioning, required GitHub environment variables, database migrations, acceptance tests, and promotion to production. The staging Supabase database is provisioned and verified; GitHub Pages activation remains pending as described there.

```powershell
npm test
node scripts/build.mjs production
```

The Pages workflow builds `main` at the site root and the `staging` branch under `/staging/`, then publishes both together. Production keeps its existing browser storage; staging uses separate queues, cached sites, photos, and Auth sessions.

---

## User Roles

The live database defines `intern`, `staff`, `registrar`, `management`, `researcher`, and `admin`. The older app still contains collector/manager assumptions; reconcile those UI checks before accepting every role in staging. Exact permissions are defined by the SQL policies and grants.

The schema uses Supabase Row Level Security. Verify live policies and grants before release; [STAGING.md](STAGING.md#findings-to-resolve-during-staging-acceptance) records permission issues identified in the checked-in baseline.

---

## Darwin Core Alignment

Field app labels map to standard DwC terms:

| App Label | Database Column | Darwin Core Term |
|-----------|----------------|-----------------|
| Specimen # | `catalogNumber` | catalogNumber |
| Date Discovered | `eventDate` | eventDate |
| Collector | `recordedBy` | recordedBy |
| Taxon | `scientific_name` | scientificName |
| Formation | `formation` | formation |
| Associations | `associated_occurrences` | associatedOccurrences |
| GPS | `decimal_latitude` / `decimal_longitude` | decimalLatitude / decimalLongitude |

Exact column names and types are in `supabase-schema.sql`.

---

## Roadmap

- [x] Phase 1 — Field Collection App (this app)
- [ ] Phase 2 — Preparation Lab App
- [ ] Phase 3 — Collections Catalog App
- [ ] Phase 4 — Admin & Reporting
- [ ] Phase 5 — Public Research Portal

---

## Contributing

This project is developed on a volunteer basis for the Wyoming Dinosaur Center. All specimen data is proprietary to WDC.

---

*Wyoming Dinosaur Center · Thermopolis, Wyoming*
