# Mizpa preservation export — 2026-12-26

Phase A of the Mizpa split approved by Ethan on 2026-12-26: the current
generator is frozen as **v2-next** on branch `v2-next` with tag
`v2-next-generator-2026-12-26` at `main` HEAD
`7ddd070be2f082375f033ef42ee7b801a3596fc7`. `main` was not touched and the
live site was not redeployed. The new diagnostic funnel lives in the separate
`mizpa-v1-current` repository.

## Why this export exists

The four core migrations applied on 2026-10-15 existed only inside the Mizpa
Supabase project (ref `hnpdebnkumcizmrngayc`, us-east-1), never in this
repository. If that project were lost, the core schema design
(organizations, projects, project_files, project_audits, agent_skills,
chat, github_syncs, profiles, user_credentials and their RLS/functions)
would be lost with it. This folder removes that single point of failure
before the old project is left to sleep.

## Contents and provenance

| File | Bytes | SHA-256 |
|---|---:|---|
| `migrations/20261015000000_mizpa_core_schema.sql` | 20767 | `290c947d9b8a5fdbc3ae735e59584c1ecad7ae812c97ec1b78ea2811199c3472` |
| `migrations/20261015000001_fix_rls_recursion.sql` | 11477 | `f6e2c5f1ea82e31014b4aa237ec31a8e94454d08ad3761978245e6540a4fbefb` |
| `migrations/20261015000002_user_credentials.sql` | 3778 | `1fb86dd3c2f1a7a2f30d96d823fed12f87e33668fc6a98aed181fbab0d8a0ea8` |
| `migrations/20261015000003_server_credential_functions.sql` | 2981 | `d81ca7e73e98b6210db647ff2669e1f848fb0c3f727451ec1b0d388dfdb0b7d3` |
| `schema-catalog.json` | 59419 | `20ee48d04ecd501c27160ed9cf25a5279d00774119f79d694f1ad01cf8946d41` |
| `schema-dump.sql` | 26478 | `0ed89359173b4881130d240861701f2a0c63d57578f23a6934726fe6d4184222` |

- `migrations/*.sql` — **original** migration statements recovered verbatim,
  statement by statement (164 statements total: 75 + 71 + 11 + 7), from
  `supabase_migrations.schema_migrations` through a read-only query. The
  stored statements have no trailing semicolon; the export added the `;`
  separators and the header comment. Nothing else was edited.
- `schema-dump.sql` — schema-only dump **reconstructed** from read-only
  catalog queries (`pg_catalog` / `information_schema`): 11 public tables,
  86 columns, 32 constraints, 24 indexes, 39 policies (public + storage),
  16 functions (bodies verbatim from `pg_get_functiondef`), extensions and
  the private `site-checkpoints` bucket configuration. It is not a
  `pg_dump`; known gaps are declared in its header (table grants returned
  no rows to the read-only role; extension schemas are comments only).
- `schema-catalog.json` — the raw catalog rows behind `schema-dump.sql`,
  kept so the reconstruction can be audited or regenerated.

No table data, auth users, emails or secrets are included anywhere in this
export. All 11 public tables held 0 rows at inventory time
(2026-12-26). The Supabase project was not modified or paused by the export.

## Known divergence (unchanged by this export)

- In the database, not previously in the repo: the four migrations above.
- In the repo, never applied to the database: the `supabase/migrations/`
  files for tasks/sites/fx_quota. The `fx_consume_quota` /
  `fx_settle_quota` functions exist in the database but reference the
  missing `fx_quota` table, so they would fail if called today.
- Edge Functions `fx-gateway` and `fetch-source` exist in the repo and are
  not deployed.

## Reactivating v2-next later

1. Restore the Mizpa Supabase project (free-tier pause is expected while it
   sleeps), or recreate the schema from `migrations/` in order.
2. Start from tag `v2-next-generator-2026-12-26` / branch `v2-next`.
3. Reconcile the core schema with the repo-only `sites`/`fx_quota`
   migrations before deploying any Edge Function.
