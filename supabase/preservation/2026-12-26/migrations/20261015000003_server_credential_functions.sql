-- Preservation export 2026-12-26 (Phase A, v2-next freeze).
-- Original migration 20261015000003_server_credential_functions recovered verbatim, statement by statement,
-- from supabase_migrations.schema_migrations in the Mizpa Supabase project
-- (ref hnpdebnkumcizmrngayc, us-east-1) via a read-only query.
-- 7 statements. The stored statements carry no trailing
-- semicolon; the ";" separators below were added by the export.
-- No table data, user data or secrets are included.

-- Server-side entry points into the credential store.
--
-- Why these exist, and why they are separate from the two functions in 20261015000002:
--
--   list_credential_providers() and delete_credential() scope themselves to auth.uid(), which is
--   correct for a browser holding its own JWT and wrong for the server. The service_role JWT this
--   server uses has no `sub` claim, so auth.uid() is NULL on every service_role call. Verified
--   directly: with a row present, the user token returned that row and the service_role token
--   returned []. The server therefore cannot ask "what does this user have configured" using a
--   function that asks the database "who is calling".
--
--   These variants take the user id as an explicit argument instead. That is only safe because
--   they are executable by service_role alone: service_role bypasses RLS anyway, so it can read
--   and write every row regardless, and no browser can reach these functions. Their only extra
--   risk over the server reading the table directly would be a grant mistake, so the grants are
--   revoked from PUBLIC, anon and authenticated, and granted to service_role explicitly.
--
--   The caller passes a user id it has already verified from a JWT. Nothing here validates that;
--   the trust boundary is the server, and the user_id it supplies is the one Supabase confirmed.

create or replace function public.list_credential_providers_for(p_user_id uuid)
returns table (kind text, provider text, configured_at timestamptz)
language sql
security definer
set search_path = public
stable
as $$
  select c.kind, c.provider, c.updated_at
  from public.user_credentials c
  where c.user_id = p_user_id
  order by c.kind, c.provider;
$$;

create or replace function public.delete_credential_for(p_user_id uuid, p_kind text, p_provider text)
returns boolean
language sql
security definer
set search_path = public
volatile
as $$
  delete from public.user_credentials
  where user_id = p_user_id
    and kind = p_kind
    and provider is not distinct from p_provider
  returning true;
$$;

revoke execute on function public.list_credential_providers_for(uuid) from public, anon, authenticated;

revoke execute on function public.delete_credential_for(uuid, text, text) from public, anon, authenticated;

grant execute on function public.list_credential_providers_for(uuid) to service_role;

grant execute on function public.delete_credential_for(uuid, text, text) to service_role;

notify pgrst, 'reload schema';
