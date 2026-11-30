# Staging and release setup

## Current project

The app is a static, vanilla JavaScript PWA. `index.html` contains authentication,
site management, specimen forms, custody history, photo handling and sync.
Supabase provides password authentication and 12 public tables: the five original
field tables plus `audit_log`, `intake_jobs`, `formations`, `taxa`, `elements`,
`vocabularies`, and `genera`. The `media` and `intake` Storage buckets are private. Browser localStorage holds pending record writes and cached
sites; IndexedDB holds pending photos. `sw.js` caches the app for offline use.
There is no application server to provision: GitHub Pages serves the files.

The original repository had no build pipeline, migrations, tests or environment
selection. Its public production Supabase URL/key were inline in the HTML.
README references to `SCHEMA.md` and `old/` did not match files in this checkout.

## Environment layout

| Environment | App source | Pages path | Supabase |
| --- | --- | --- | --- |
| Production | `main` | `/WyomingDinosaurCenterFieldSheet/` | Existing `xgvulkoqtqvgyprggvay` project |
| Staging | `staging` | `/WyomingDinosaurCenterFieldSheet/staging/` | `numaywmbqrnrxpzugswu` (`wdc-field-staging`) |

The expected URLs, assuming the README's GitHub Pages configuration, are:

- Production: https://rickglatoo.github.io/WyomingDinosaurCenterFieldSheet/
- Staging: https://rickglatoo.github.io/WyomingDinosaurCenterFieldSheet/staging/

The staging database was created and verified on 2026-11-30. Pages hosting is
still pending. Production Auth currently has Site URL
`https://wyomingdinosaurcenter.github.io`; verify the actual production hosting
URL before changing publishing settings. The URLs above describe the planned
layout in this repository, not a verified live deployment.
The combined workflow also works under a custom domain because asset URLs and
service-worker precache paths are relative to each app's scope.

GitHub Pages publishes one combined artifact. On a push to either branch,
`pages.yml` checks out `main` for the root app and `staging` for `/staging/`.
Both builds must pass before deployment. A staging push rebuilds production from
`main`; it does not promote staging app code into the production folder.
Configuration failures leave the previously deployed site in place. Because
deployment is shared, a failing staging build also blocks production publication.

Each app uses its own worker cache. Staging also namespaces localStorage,
IndexedDB and Auth sessions by its Supabase project reference. Existing production
storage names remain intact to preserve pending field work. Staging shows a
test-data banner and has a distinct installed-app name. A production configuration
on a `/staging/` path is rejected before a Supabase client is created.

Both paths share a browser origin. This separates normal application behavior,
but is not a security sandbox for untrusted JavaScript. Only trusted collaborators
should publish staging code; use a separate hostname if untrusted code previews
are needed in future. Before first testing on an existing field device, load
production online, reload it once so the new worker controls the page, then open
staging. Older installed workers used origin-wide cache searches and cleanup.

## 1. Provision the staging Supabase project

The staging project is provisioned in the **Wyoming Dinosaur Center** organization
in **us-west-2**, alongside production:

- Name: `wdc-field-staging`
- Project reference: `numaywmbqrnrxpzugswu`
- URL: https://numaywmbqrnrxpzugswu.supabase.co
- Dashboard: https://supabase.com/dashboard/project/numaywmbqrnrxpzugswu
- The generated database password is stored encrypted under the current Windows
  user's LocalAppData WDC directory, outside the repository. No secret is committed.

The initial migration was replaced **before its first application** with a
schema-only snapshot of the live production database on 2026-11-30. The live
database had substantially outgrown the original repository SQL, including six
roles: `intern`, `staff`, `registrar`, `management`, `researcher`, `admin`.
The baseline was applied to the empty staging database in a transaction and
recorded as version `20261130000000` in its Supabase migration history.
**Do not initialize this staging project again.** Add new migrations instead.

Verified staging matches production for all 12 tables and 186 column types, both
enums, all constraints and indexes, four functions, 11 triggers, 35 public/Storage
policies, table grants and both bucket configurations. A staging-only transaction
verified the Auth profile trigger, an intern's site/specimen/custody/media writes,
specimen update and audit events; it was rolled back. All 12 tables, Auth users
and Storage objects remain empty. No production records, users or photos were
copied, and production was not modified. Reference/lookup rows are also empty;
add reviewed sample data before testing any feature that depends on them.

Staging Auth Site URL and allowed redirect URL point only to the planned staging
Pages URL. Email/password Auth is enabled with email confirmation, matching the
selected production settings. SMTP settings, OAuth provider secrets, Edge
Functions and external integrations were not copied.

For **another new, empty project**, apply the migration files once. The baseline
requires PostgreSQL 17, reflected in local Supabase configuration. Never apply
this baseline to an existing production database. Before future production
migrations, compare against production again and reconcile migration history
without replaying the baseline.

Create dedicated test users through Authentication and promote a test admin with:

```sql
update public.profiles set role = 'admin'
where email = 'your-staging-test-user@example.com';
```

Also create intern, staff, management and any other role-specific test users. In staging Auth URL configuration,
set Site URL to the staging URL above and add that exact URL to allowed redirect
URLs. Configure any invitation/recovery email settings separately. The current
app signs in with email/password; recovery and invitation completion screens are
not implemented in this repository.

## 2. Configure GitHub

Create an environment named `staging` under repository Settings → Environments.
Allow its deployments from `staging`. Add these environment **variables**:

| Name | Value |
| --- | --- |
| `SUPABASE_PROJECT_REF` | New staging project reference |
| `SUPABASE_URL` | `https://<staging-project-ref>.supabase.co` (no trailing slash) |
| `SUPABASE_ANON_KEY` | Staging publishable or anon key |

For the optional database migration workflow, add environment **secrets**:

| Name | Value |
| --- | --- |
| `SUPABASE_ACCESS_TOKEN` | Token for an account authorized to manage staging |
| `SUPABASE_DB_PASSWORD` | Staging database password |

Do not add production database credentials to this environment. The database
workflow checks that its project reference matches the staging app URL and
rejects the known production project before running Supabase commands.

Review/merge this setup into `main`, then create `staging` from that same commit.
Both branches need the new build files before the first combined deployment.
During initial rollout, workflows may fail until both branches and variables
exist; the previous deployment remains available.

Change repository Settings → Pages → Build and deployment → Source to **GitHub
Actions**. Allow both `main` and `staging` to deploy to the `github-pages`
environment. Remove/disable any previous Pages publisher so it cannot overwrite
the combined artifact. Keep `main` protected and require the `Check app` check
on pull requests; restrict direct pushes so features are tested on staging first.

The current staging database already has the baseline applied. Run **Apply
staging database migrations** from the Actions tab on the `staging` branch only
when adding later migrations. Then run **Deploy production and staging** from `main` or `staging`
and confirm both URLs load. No production database migration is automated here.

## 3. Local checks

Node.js 22 or newer is needed for tooling; the app itself still runs as static
files and needs no npm dependencies.

```powershell
npm test
node scripts/build.mjs production

$env:SUPABASE_URL = 'https://<staging-project-ref>.supabase.co'
$env:SUPABASE_ANON_KEY = '<staging-publishable-or-anon-key>'
node scripts/build.mjs staging
Remove-Item Env:SUPABASE_URL, Env:SUPABASE_ANON_KEY
```

Serve `dist/staging` with a local static HTTP server to preview staging. Never
serve repository source as a staging deployment: checked-in `config.js` targets
production to retain compatibility with the current branch-based Pages site.
Builds write separate public configurations to `dist/production` and
`dist/staging`; staging has no fallback credentials. Only those build outputs
are uploaded, so SQL, documentation, tests and workflow source are excluded.

## 4. Test and release future changes

1. Create a feature branch and open a PR into `staging`; require checks to pass.
2. Add database changes as new timestamped SQL files in `supabase/migrations`.
   Do not edit previously applied migrations. Prefer additive schema changes
   compatible with the currently running production app.
3. Merge into `staging`. If needed, run its database migration workflow, then
   rerun Pages deployment. Test with synthetic data and the relevant live user roles.
4. Test login/logout, site creation/editing/archive, specimen creation/editing,
   custody events, photo upload/viewing, offline save/reconnect, and installed
   iPhone/iPad behavior. Confirm test records/photos appear only in staging and
   production drafts remain visible in production after switching environments.
5. Open a PR from `staging` to `main`, record the tested commit and results, and
   review any database migration separately. Compare/back up production before
   applying only the new reviewed migration; never run the initial baseline
   there. Establish production migration history only after live-schema review.
6. Merge the tested app changes to `main` to publish production. Verify the
   production Supabase project and perform a small smoke test after deployment.

For an app rollback, revert the release on `main` and redeploy the combined site.
Do not reset the production database or rewrite applied migrations. Use a
reviewed forward migration for database problems. Older app code must remain
compatible with schema changes and existing queued offline records.

## Findings to resolve during staging acceptance

- Production stores `approx_position_known` and `ready_for_removal` as text,
  while the older app writes booleans and reads these fields by truthiness.
  Staging preserves the live types; correct the client or add a reviewed
  conversion migration before relying on round-trip Yes/No behavior.
- Production roles have moved beyond the app's collector/manager checks.
  Test and reconcile each role's UI behavior against the live policies.
- The checked-in profile update policy permits a user to update their own row
  without limiting columns. The live table grants also allow UPDATE, so the
  inherited policy/grant combination needs a separate fix to prevent users
  from changing their own roles.
- Fresh-schema Storage policies permit insert/select/delete but do not provide
  UPDATE, while photo uploads use `upsert: true`. Retrying an existing photo path
  may fail; exercise retry behavior and compare live policies.
- Sync catches some errors without surfacing them, and the specimen save flow
  can say “saved and synced” with queue items still pending. Acceptance should
  check database rows and remaining queue items, not only toast messages.
- Live location updates have role restrictions, while signed-in users can
  create locations and the client may later update them. Test permissions and
  queue retries by role before adjusting that existing behavior.

The schema and grants were checked against production; UI retry and error
behaviors still need staging browser/device tests. Existing application and
permission behavior was preserved during schema replication.

## References

- [Supabase: managing environments](https://supabase.com/docs/guides/deployment/managing-environments)
- [GitHub: custom GitHub Pages workflows](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages)
