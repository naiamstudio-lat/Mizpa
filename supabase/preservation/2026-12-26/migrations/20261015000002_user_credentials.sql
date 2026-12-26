-- Preservation export 2026-12-26 (Phase A, v2-next freeze).
-- Original migration 20261015000002_user_credentials recovered verbatim, statement by statement,
-- from supabase_migrations.schema_migrations in the Mizpa Supabase project
-- (ref hnpdebnkumcizmrngayc, us-east-1) via a read-only query.
-- 11 statements. The stored statements carry no trailing
-- semicolon; the ";" separators below were added by the export.
-- No table data, user data or secrets are included.

-- Server-side credential storage.
--
-- Purpose: a user configures their LLM key and GitHub token once, and it is
-- available on every device they sign in from. Today both live in
-- localStorage, which is why they must be re-entered per browser, and which
-- also means the key is readable by anything running in the page.
--
-- Access model, and it is deliberately unusual:
--
--   This table has RLS enabled and NO policies. In Postgres that denies every
--   access to anon and authenticated, while the service_role key bypasses RLS
--   entirely. The consequence is that the secret can only be read by the
--   Mizpa server, never by a browser holding a Supabase token.
--
--   Row level security cannot hide a column, so a policy that merely scoped
--   rows to auth.uid() would still let a client read `secret` for its own row.
--   Denying the client entirely is the only shape that actually keeps the key
--   off the device.
--
--   The UI still needs to know whether a provider is configured, without
--   learning the key. That is what the metadata function at the bottom is for.

create table public.user_credentials (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  kind text not null,
  provider text,
  label text,
  secret text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint user_credentials_kind_check
    check (kind in ('byok', 'github')),
  unique (user_id, kind, provider)
);

create index user_credentials_user_id_idx on public.user_credentials (user_id);

create trigger user_credentials_updated_at
  before update on public.user_credentials
  for each row execute function public.handle_updated_at();

alter table public.user_credentials enable row level security;

-- Intentionally no policies. See the header note.

-- ---------------------------------------------------------------------------
-- Metadata only
--
-- Lets the settings UI render "Gemini configured" and list which providers a
-- user has set up, without ever returning the secret. SECURITY DEFINER because
-- the table itself is closed to the caller.
-- ---------------------------------------------------------------------------

create or replace function public.list_credential_providers()
returns table (kind text, provider text, configured_at timestamptz)
language sql
security definer
set search_path = public
stable
as $$
  select c.kind, c.provider, c.updated_at
  from public.user_credentials c
  where c.user_id = auth.uid()
  order by c.kind, c.provider;
$$;

create or replace function public.delete_credential(p_kind text, p_provider text)
returns boolean
language sql
security definer
set search_path = public
volatile
as $$
  delete from public.user_credentials
  where user_id = auth.uid()
    and kind = p_kind
    and provider is not distinct from p_provider
  returning true;
$$;

revoke execute on function public.list_credential_providers() from public, anon;

revoke execute on function public.delete_credential(text, text) from public, anon;

grant execute on function public.list_credential_providers() to authenticated;

grant execute on function public.delete_credential(text, text) to authenticated;

notify pgrst, 'reload schema';
