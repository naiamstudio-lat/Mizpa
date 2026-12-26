-- Preservation export 2026-12-26 (Phase A, v2-next freeze).
-- Original migration 20261015000001_fix_rls_recursion recovered verbatim, statement by statement,
-- from supabase_migrations.schema_migrations in the Mizpa Supabase project
-- (ref hnpdebnkumcizmrngayc, us-east-1) via a read-only query.
-- 71 statements. The stored statements carry no trailing
-- semicolon; the ";" separators below were added by the export.
-- No table data, user data or secrets are included.

-- Fix infinite recursion in the organization RLS policies.
--
-- The first migration created a mutual dependency:
--
--   organizations select policy      -> queries organization_members
--   organization_members select policy -> queries organizations
--
-- Postgres refuses to evaluate that pair: every statement touching a project
-- scoped table failed with "infinite recursion detected in policy for relation
-- organization_members" (42P17). Eight of the ten tables were unusable at
-- runtime even though the dashboard showed RLS enabled on all of them.
--
-- The standard fix is to resolve membership through SECURITY DEFINER functions.
-- They execute as the table owner and bypass RLS on the tables they read, so a
-- policy never has to traverse another RLS protected table and the cycle cannot
-- form.

-- ---------------------------------------------------------------------------
-- Membership helpers
-- ---------------------------------------------------------------------------

create or replace function public.is_org_owner(org_id uuid)
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select exists (
    select 1 from public.organizations o
    where o.id = org_id and o.owner_id = auth.uid()
  );
$$;

create or replace function public.is_org_member(org_id uuid)
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select
    exists (
      select 1 from public.organizations o
      where o.id = org_id and o.owner_id = auth.uid()
    )
    or exists (
      select 1 from public.organization_members m
      where m.organization_id = org_id and m.user_id = auth.uid()
    );
$$;

create or replace function public.can_access_project(project_uuid uuid)
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select exists (
    select 1 from public.projects p
    where p.id = project_uuid and public.is_org_member(p.organization_id)
  );
$$;

create or replace function public.can_access_chat_session(session_uuid uuid)
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select exists (
    select 1 from public.chat_sessions s
    where s.id = session_uuid and public.can_access_project(s.project_id)
  );
$$;

-- These functions answer a membership question. Anonymous callers have no
-- membership to ask about, so they get no access to the helpers at all.
revoke execute on function public.is_org_owner(uuid) from public, anon;

revoke execute on function public.is_org_member(uuid) from public, anon;

revoke execute on function public.can_access_project(uuid) from public, anon;

revoke execute on function public.can_access_chat_session(uuid) from public, anon;

grant execute on function public.is_org_owner(uuid) to authenticated;

grant execute on function public.is_org_member(uuid) to authenticated;

grant execute on function public.can_access_project(uuid) to authenticated;

grant execute on function public.can_access_chat_session(uuid) to authenticated;

-- ---------------------------------------------------------------------------
-- Organizations
-- ---------------------------------------------------------------------------

drop policy if exists "Members can view their organizations" on public.organizations;

create policy "Members can view their organizations"
  on public.organizations for select
  using (owner_id = auth.uid() or public.is_org_member(id));

-- ---------------------------------------------------------------------------
-- Membership
-- ---------------------------------------------------------------------------

drop policy if exists "Members can view membership" on public.organization_members;

create policy "Members can view membership"
  on public.organization_members for select
  using (user_id = auth.uid() or public.is_org_owner(organization_id));

drop policy if exists "Owners can add members" on public.organization_members;

create policy "Owners can add members"
  on public.organization_members for insert
  with check (public.is_org_owner(organization_id));

drop policy if exists "Owners can remove members" on public.organization_members;

create policy "Owners can remove members"
  on public.organization_members for delete
  using (public.is_org_owner(organization_id));

-- ---------------------------------------------------------------------------
-- Projects
-- ---------------------------------------------------------------------------

drop policy if exists "Members can view projects" on public.projects;

create policy "Members can view projects"
  on public.projects for select
  using (public.is_org_member(organization_id));

drop policy if exists "Members can create projects" on public.projects;

create policy "Members can create projects"
  on public.projects for insert
  with check (public.is_org_member(organization_id));

drop policy if exists "Members can update projects" on public.projects;

create policy "Members can update projects"
  on public.projects for update
  using (public.is_org_member(organization_id));

drop policy if exists "Members can delete projects" on public.projects;

create policy "Members can delete projects"
  on public.projects for delete
  using (public.is_org_member(organization_id));

-- ---------------------------------------------------------------------------
-- Project files
-- ---------------------------------------------------------------------------

drop policy if exists "Members can view project files" on public.project_files;

create policy "Members can view project files"
  on public.project_files for select
  using (public.can_access_project(project_id));

drop policy if exists "Members can create project files" on public.project_files;

create policy "Members can create project files"
  on public.project_files for insert
  with check (public.can_access_project(project_id));

drop policy if exists "Members can update project files" on public.project_files;

create policy "Members can update project files"
  on public.project_files for update
  using (public.can_access_project(project_id));

drop policy if exists "Members can delete project files" on public.project_files;

create policy "Members can delete project files"
  on public.project_files for delete
  using (public.can_access_project(project_id));

-- ---------------------------------------------------------------------------
-- Audits
-- ---------------------------------------------------------------------------

drop policy if exists "Members can view audits" on public.project_audits;

create policy "Members can view audits"
  on public.project_audits for select
  using (public.can_access_project(project_id));

drop policy if exists "Members can create audits" on public.project_audits;

create policy "Members can create audits"
  on public.project_audits for insert
  with check (public.can_access_project(project_id));

drop policy if exists "Members can delete audits" on public.project_audits;

create policy "Members can delete audits"
  on public.project_audits for delete
  using (public.can_access_project(project_id));

-- ---------------------------------------------------------------------------
-- Chat sessions
-- ---------------------------------------------------------------------------

drop policy if exists "Members can view chat sessions" on public.chat_sessions;

create policy "Members can view chat sessions"
  on public.chat_sessions for select
  using (public.can_access_project(project_id));

drop policy if exists "Members can create chat sessions" on public.chat_sessions;

create policy "Members can create chat sessions"
  on public.chat_sessions for insert
  with check (public.can_access_project(project_id));

drop policy if exists "Members can update chat sessions" on public.chat_sessions;

create policy "Members can update chat sessions"
  on public.chat_sessions for update
  using (public.can_access_project(project_id));

drop policy if exists "Members can delete chat sessions" on public.chat_sessions;

create policy "Members can delete chat sessions"
  on public.chat_sessions for delete
  using (public.can_access_project(project_id));

-- ---------------------------------------------------------------------------
-- Chat messages
-- ---------------------------------------------------------------------------

drop policy if exists "Members can view chat messages" on public.chat_messages;

create policy "Members can view chat messages"
  on public.chat_messages for select
  using (public.can_access_chat_session(session_id));

drop policy if exists "Members can create chat messages" on public.chat_messages;

create policy "Members can create chat messages"
  on public.chat_messages for insert
  with check (public.can_access_chat_session(session_id));

drop policy if exists "Members can delete chat messages" on public.chat_messages;

create policy "Members can delete chat messages"
  on public.chat_messages for delete
  using (public.can_access_chat_session(session_id));

-- ---------------------------------------------------------------------------
-- Agent skills
-- ---------------------------------------------------------------------------

drop policy if exists "Members can view skills" on public.agent_skills;

create policy "Members can view skills"
  on public.agent_skills for select
  using (public.can_access_project(project_id));

drop policy if exists "Members can create skills" on public.agent_skills;

create policy "Members can create skills"
  on public.agent_skills for insert
  with check (public.can_access_project(project_id));

drop policy if exists "Members can update skills" on public.agent_skills;

create policy "Members can update skills"
  on public.agent_skills for update
  using (public.can_access_project(project_id));

drop policy if exists "Members can delete skills" on public.agent_skills;

create policy "Members can delete skills"
  on public.agent_skills for delete
  using (public.can_access_project(project_id));

-- ---------------------------------------------------------------------------
-- Github syncs
-- ---------------------------------------------------------------------------

drop policy if exists "Members can view github syncs" on public.github_syncs;

create policy "Members can view github syncs"
  on public.github_syncs for select
  using (public.can_access_project(project_id));

drop policy if exists "Members can create github syncs" on public.github_syncs;

create policy "Members can create github syncs"
  on public.github_syncs for insert
  with check (public.can_access_project(project_id));

drop policy if exists "Members can update github syncs" on public.github_syncs;

create policy "Members can update github syncs"
  on public.github_syncs for update
  using (public.can_access_project(project_id));

-- Notifications for the PostgREST schema cache, so new tables and function
-- signatures are visible to the API without waiting for a reload.
notify pgrst, 'reload schema';
