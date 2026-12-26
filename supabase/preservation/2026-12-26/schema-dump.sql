-- Mizpa public schema dump, reconstructed 2026-12-26 from read-only catalog
-- queries (pg_catalog / information_schema) against the Mizpa Supabase
-- project (ref hnpdebnkumcizmrngayc, us-east-1). This is NOT a pg_dump:
-- table/column/constraint/index/policy definitions were reassembled from
-- catalog rows; function bodies are verbatim pg_get_functiondef output.
-- No table data, auth users, emails or secrets are included.
-- Known gaps: table grants returned no rows to the read-only role, so
-- GRANT statements are not reproduced; extension schemas are listed as
-- comments only. The authoritative history is migrations/ in this folder.

-- Extensions present:
--   pg_stat_statements 1.11
--   pgcrypto 1.3
--   pgmq 1.5.1
--   plpgsql 1.0
--   supabase_vault 0.3.1
--   uuid-ossp 1.1

CREATE TABLE public."agent_skills" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "project_id" uuid NOT NULL,
  "name" text NOT NULL,
  "description" text,
  "content" text DEFAULT ''::text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public."chat_messages" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "session_id" uuid NOT NULL,
  "role" text NOT NULL,
  "content" text DEFAULT ''::text NOT NULL,
  "tool_calls" jsonb,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public."chat_sessions" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "project_id" uuid NOT NULL,
  "title" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public."github_syncs" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "project_id" uuid NOT NULL,
  "commit_sha" text,
  "status" text DEFAULT 'pending'::text NOT NULL,
  "logs" jsonb,
  "last_synced_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public."organization_members" (
  "organization_id" uuid NOT NULL,
  "user_id" uuid NOT NULL,
  "role" text DEFAULT 'member'::text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public."organizations" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "owner_id" uuid NOT NULL,
  "name" text NOT NULL,
  "slug" text NOT NULL,
  "tier" text DEFAULT 'free'::text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public."profiles" (
  "id" uuid NOT NULL,
  "email" text,
  "display_name" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public."project_audits" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "project_id" uuid NOT NULL,
  "source_url" text NOT NULL,
  "overall_score" integer,
  "fidelity_score" integer,
  "fidelity_breakdown" jsonb,
  "metrics" jsonb,
  "extracted_tokens" jsonb,
  "readiness_level" text,
  "summary_text" text,
  "generated_llms_txt" text,
  "generated_llms_full_txt" text,
  "generated_agents_md" text,
  "generated_design_md" text,
  "design_tokens" jsonb,
  "requires_browser_rendering" boolean DEFAULT false NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public."project_files" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "project_id" uuid NOT NULL,
  "path" text NOT NULL,
  "content" text DEFAULT ''::text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public."projects" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "name" text NOT NULL,
  "template" text DEFAULT 'vite'::text NOT NULL,
  "target_url" text,
  "is_cloned_replica" boolean DEFAULT false NOT NULL,
  "git_repo" jsonb,
  "gist_id" text,
  "gist_url" text,
  "last_synced_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public."user_credentials" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "user_id" uuid NOT NULL,
  "kind" text NOT NULL,
  "provider" text,
  "label" text,
  "secret" text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

-- Constraints (pg_get_constraintdef):
ALTER TABLE public."agent_skills" ADD CONSTRAINT "agent_skills_pkey" PRIMARY KEY (id);
ALTER TABLE public."agent_skills" ADD CONSTRAINT "agent_skills_project_id_fkey" FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;
ALTER TABLE public."agent_skills" ADD CONSTRAINT "agent_skills_project_id_name_key" UNIQUE (project_id, name);
ALTER TABLE public."chat_messages" ADD CONSTRAINT "chat_messages_pkey" PRIMARY KEY (id);
ALTER TABLE public."chat_messages" ADD CONSTRAINT "chat_messages_role_check" CHECK ((role = ANY (ARRAY['user'::text, 'assistant'::text, 'system'::text, 'tool'::text])));
ALTER TABLE public."chat_messages" ADD CONSTRAINT "chat_messages_session_id_fkey" FOREIGN KEY (session_id) REFERENCES chat_sessions(id) ON DELETE CASCADE;
ALTER TABLE public."chat_sessions" ADD CONSTRAINT "chat_sessions_pkey" PRIMARY KEY (id);
ALTER TABLE public."chat_sessions" ADD CONSTRAINT "chat_sessions_project_id_fkey" FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;
ALTER TABLE public."github_syncs" ADD CONSTRAINT "github_syncs_pkey" PRIMARY KEY (id);
ALTER TABLE public."github_syncs" ADD CONSTRAINT "github_syncs_project_id_fkey" FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;
ALTER TABLE public."github_syncs" ADD CONSTRAINT "github_syncs_status_check" CHECK ((status = ANY (ARRAY['pending'::text, 'syncing'::text, 'success'::text, 'error'::text])));
ALTER TABLE public."organization_members" ADD CONSTRAINT "organization_members_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;
ALTER TABLE public."organization_members" ADD CONSTRAINT "organization_members_pkey" PRIMARY KEY (organization_id, user_id);
ALTER TABLE public."organization_members" ADD CONSTRAINT "organization_members_role_check" CHECK ((role = ANY (ARRAY['owner'::text, 'admin'::text, 'member'::text])));
ALTER TABLE public."organization_members" ADD CONSTRAINT "organization_members_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public."organizations" ADD CONSTRAINT "organizations_owner_id_fkey" FOREIGN KEY (owner_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public."organizations" ADD CONSTRAINT "organizations_pkey" PRIMARY KEY (id);
ALTER TABLE public."organizations" ADD CONSTRAINT "organizations_tier_check" CHECK ((tier = ANY (ARRAY['free'::text, 'pro'::text, 'team'::text, 'enterprise'::text])));
ALTER TABLE public."profiles" ADD CONSTRAINT "profiles_id_fkey" FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public."profiles" ADD CONSTRAINT "profiles_pkey" PRIMARY KEY (id);
ALTER TABLE public."project_audits" ADD CONSTRAINT "project_audits_pkey" PRIMARY KEY (id);
ALTER TABLE public."project_audits" ADD CONSTRAINT "project_audits_project_id_fkey" FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;
ALTER TABLE public."project_files" ADD CONSTRAINT "project_files_pkey" PRIMARY KEY (id);
ALTER TABLE public."project_files" ADD CONSTRAINT "project_files_project_id_fkey" FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;
ALTER TABLE public."project_files" ADD CONSTRAINT "project_files_project_id_path_key" UNIQUE (project_id, path);
ALTER TABLE public."projects" ADD CONSTRAINT "projects_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE;
ALTER TABLE public."projects" ADD CONSTRAINT "projects_pkey" PRIMARY KEY (id);
ALTER TABLE public."projects" ADD CONSTRAINT "projects_template_check" CHECK ((template = ANY (ARRAY['vite'::text, 'next'::text, 'astro'::text, 'node'::text])));
ALTER TABLE public."user_credentials" ADD CONSTRAINT "user_credentials_kind_check" CHECK ((kind = ANY (ARRAY['byok'::text, 'github'::text])));
ALTER TABLE public."user_credentials" ADD CONSTRAINT "user_credentials_pkey" PRIMARY KEY (id);
ALTER TABLE public."user_credentials" ADD CONSTRAINT "user_credentials_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public."user_credentials" ADD CONSTRAINT "user_credentials_user_id_kind_provider_key" UNIQUE (user_id, kind, provider);

-- Indexes not backing a constraint (pg_indexes.indexdef verbatim):
-- (constraint-backed, skipped) CREATE UNIQUE INDEX agent_skills_pkey ON public.agent_skills USING btree (id);
CREATE INDEX agent_skills_project_id_idx ON public.agent_skills USING btree (project_id);
-- (constraint-backed, skipped) CREATE UNIQUE INDEX agent_skills_project_id_name_key ON public.agent_skills USING btree (project_id, name);
-- (constraint-backed, skipped) CREATE UNIQUE INDEX chat_messages_pkey ON public.chat_messages USING btree (id);
CREATE INDEX chat_messages_session_id_idx ON public.chat_messages USING btree (session_id);
-- (constraint-backed, skipped) CREATE UNIQUE INDEX chat_sessions_pkey ON public.chat_sessions USING btree (id);
CREATE INDEX chat_sessions_project_id_idx ON public.chat_sessions USING btree (project_id);
-- (constraint-backed, skipped) CREATE UNIQUE INDEX github_syncs_pkey ON public.github_syncs USING btree (id);
CREATE INDEX github_syncs_project_id_idx ON public.github_syncs USING btree (project_id);
-- (constraint-backed, skipped) CREATE UNIQUE INDEX organization_members_pkey ON public.organization_members USING btree (organization_id, user_id);
CREATE INDEX organization_members_user_id_idx ON public.organization_members USING btree (user_id);
CREATE UNIQUE INDEX organizations_owner_slug_key ON public.organizations USING btree (owner_id, slug);
-- (constraint-backed, skipped) CREATE UNIQUE INDEX organizations_pkey ON public.organizations USING btree (id);
-- (constraint-backed, skipped) CREATE UNIQUE INDEX profiles_pkey ON public.profiles USING btree (id);
-- (constraint-backed, skipped) CREATE UNIQUE INDEX project_audits_pkey ON public.project_audits USING btree (id);
CREATE INDEX project_audits_project_id_idx ON public.project_audits USING btree (project_id);
-- (constraint-backed, skipped) CREATE UNIQUE INDEX project_files_pkey ON public.project_files USING btree (id);
CREATE INDEX project_files_project_id_idx ON public.project_files USING btree (project_id);
-- (constraint-backed, skipped) CREATE UNIQUE INDEX project_files_project_id_path_key ON public.project_files USING btree (project_id, path);
CREATE INDEX projects_organization_id_idx ON public.projects USING btree (organization_id);
-- (constraint-backed, skipped) CREATE UNIQUE INDEX projects_pkey ON public.projects USING btree (id);
-- (constraint-backed, skipped) CREATE UNIQUE INDEX user_credentials_pkey ON public.user_credentials USING btree (id);
CREATE INDEX user_credentials_user_id_idx ON public.user_credentials USING btree (user_id);
-- (constraint-backed, skipped) CREATE UNIQUE INDEX user_credentials_user_id_kind_provider_key ON public.user_credentials USING btree (user_id, kind, provider);

-- Row level security:
ALTER TABLE public."agent_skills" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."chat_messages" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."chat_sessions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."github_syncs" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."organization_members" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."organizations" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."profiles" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."project_audits" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."project_files" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."projects" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."user_credentials" ENABLE ROW LEVEL SECURITY;

-- Policies (pg_policies; public and storage schemas):
CREATE POLICY "Members can create skills" ON public."agent_skills" FOR INSERT TO public WITH CHECK (can_access_project(project_id));
CREATE POLICY "Members can delete skills" ON public."agent_skills" FOR DELETE TO public USING (can_access_project(project_id));
CREATE POLICY "Members can update skills" ON public."agent_skills" FOR UPDATE TO public USING (can_access_project(project_id));
CREATE POLICY "Members can view skills" ON public."agent_skills" FOR SELECT TO public USING (can_access_project(project_id));
CREATE POLICY "Members can create chat messages" ON public."chat_messages" FOR INSERT TO public WITH CHECK (can_access_chat_session(session_id));
CREATE POLICY "Members can delete chat messages" ON public."chat_messages" FOR DELETE TO public USING (can_access_chat_session(session_id));
CREATE POLICY "Members can view chat messages" ON public."chat_messages" FOR SELECT TO public USING (can_access_chat_session(session_id));
CREATE POLICY "Members can create chat sessions" ON public."chat_sessions" FOR INSERT TO public WITH CHECK (can_access_project(project_id));
CREATE POLICY "Members can delete chat sessions" ON public."chat_sessions" FOR DELETE TO public USING (can_access_project(project_id));
CREATE POLICY "Members can update chat sessions" ON public."chat_sessions" FOR UPDATE TO public USING (can_access_project(project_id));
CREATE POLICY "Members can view chat sessions" ON public."chat_sessions" FOR SELECT TO public USING (can_access_project(project_id));
CREATE POLICY "Members can create github syncs" ON public."github_syncs" FOR INSERT TO public WITH CHECK (can_access_project(project_id));
CREATE POLICY "Members can update github syncs" ON public."github_syncs" FOR UPDATE TO public USING (can_access_project(project_id));
CREATE POLICY "Members can view github syncs" ON public."github_syncs" FOR SELECT TO public USING (can_access_project(project_id));
CREATE POLICY "Members can view membership" ON public."organization_members" FOR SELECT TO public USING (((user_id = auth.uid()) OR is_org_owner(organization_id)));
CREATE POLICY "Owners can add members" ON public."organization_members" FOR INSERT TO public WITH CHECK (is_org_owner(organization_id));
CREATE POLICY "Owners can remove members" ON public."organization_members" FOR DELETE TO public USING (is_org_owner(organization_id));
CREATE POLICY "Members can view their organizations" ON public."organizations" FOR SELECT TO public USING (((owner_id = auth.uid()) OR is_org_member(id)));
CREATE POLICY "Owners can delete their organizations" ON public."organizations" FOR DELETE TO public USING ((owner_id = auth.uid()));
CREATE POLICY "Owners can update their organizations" ON public."organizations" FOR UPDATE TO public USING ((owner_id = auth.uid()));
CREATE POLICY "Users can create organizations" ON public."organizations" FOR INSERT TO public WITH CHECK ((owner_id = auth.uid()));
CREATE POLICY "Users can insert own profile" ON public."profiles" FOR INSERT TO public WITH CHECK ((auth.uid() = id));
CREATE POLICY "Users can update own profile" ON public."profiles" FOR UPDATE TO public USING ((auth.uid() = id));
CREATE POLICY "Users can view own profile" ON public."profiles" FOR SELECT TO public USING ((auth.uid() = id));
CREATE POLICY "Members can create audits" ON public."project_audits" FOR INSERT TO public WITH CHECK (can_access_project(project_id));
CREATE POLICY "Members can delete audits" ON public."project_audits" FOR DELETE TO public USING (can_access_project(project_id));
CREATE POLICY "Members can view audits" ON public."project_audits" FOR SELECT TO public USING (can_access_project(project_id));
CREATE POLICY "Members can create project files" ON public."project_files" FOR INSERT TO public WITH CHECK (can_access_project(project_id));
CREATE POLICY "Members can delete project files" ON public."project_files" FOR DELETE TO public USING (can_access_project(project_id));
CREATE POLICY "Members can update project files" ON public."project_files" FOR UPDATE TO public USING (can_access_project(project_id));
CREATE POLICY "Members can view project files" ON public."project_files" FOR SELECT TO public USING (can_access_project(project_id));
CREATE POLICY "Members can create projects" ON public."projects" FOR INSERT TO public WITH CHECK (is_org_member(organization_id));
CREATE POLICY "Members can delete projects" ON public."projects" FOR DELETE TO public USING (is_org_member(organization_id));
CREATE POLICY "Members can update projects" ON public."projects" FOR UPDATE TO public USING (is_org_member(organization_id));
CREATE POLICY "Members can view projects" ON public."projects" FOR SELECT TO public USING (is_org_member(organization_id));
CREATE POLICY "Users delete own site checkpoints" ON storage."objects" FOR DELETE TO public USING (((bucket_id = 'site-checkpoints'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));
CREATE POLICY "Users read own site checkpoints" ON storage."objects" FOR SELECT TO public USING (((bucket_id = 'site-checkpoints'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));
CREATE POLICY "Users update own site checkpoints" ON storage."objects" FOR UPDATE TO public USING (((bucket_id = 'site-checkpoints'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text))) WITH CHECK (((bucket_id = 'site-checkpoints'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text) AND (owner = auth.uid())));
CREATE POLICY "Users upload own site checkpoints" ON storage."objects" FOR INSERT TO public WITH CHECK (((bucket_id = 'site-checkpoints'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text) AND (owner = auth.uid())));

-- Functions (pg_get_functiondef verbatim):
-- can_access_chat_session(session_uuid uuid) language=sql security_definer=True
CREATE OR REPLACE FUNCTION public.can_access_chat_session(session_uuid uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.chat_sessions s
    where s.id = session_uuid and public.can_access_project(s.project_id)
  );
$function$;

-- can_access_project(project_uuid uuid) language=sql security_definer=True
CREATE OR REPLACE FUNCTION public.can_access_project(project_uuid uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.projects p
    where p.id = project_uuid and public.is_org_member(p.organization_id)
  );
$function$;

-- delete_credential(p_kind text, p_provider text) language=sql security_definer=True
CREATE OR REPLACE FUNCTION public.delete_credential(p_kind text, p_provider text)
 RETURNS boolean
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  delete from public.user_credentials
  where user_id = auth.uid()
    and kind = p_kind
    and provider is not distinct from p_provider
  returning true;
$function$;

-- delete_credential_for(p_user_id uuid, p_kind text, p_provider text) language=sql security_definer=True
CREATE OR REPLACE FUNCTION public.delete_credential_for(p_user_id uuid, p_kind text, p_provider text)
 RETURNS boolean
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  delete from public.user_credentials
  where user_id = p_user_id
    and kind = p_kind
    and provider is not distinct from p_provider
  returning true;
$function$;

-- fx_consume_quota(p_user_id uuid, p_cost bigint, p_window interval, p_default_limit bigint) language=plpgsql security_definer=True
CREATE OR REPLACE FUNCTION public.fx_consume_quota(p_user_id uuid, p_cost bigint, p_window interval DEFAULT '1 day'::interval, p_default_limit bigint DEFAULT 200000)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_used bigint;
  v_reset boolean;
begin
  if p_cost <= 0 then
    raise exception 'fx_consume_quota: cost must be positive, got %', p_cost
      using errcode = '22023';
  end if;

  if p_window is null or p_window <= interval '0 seconds' then
    raise exception 'fx_consume_quota: window must be positive, got %', p_window
      using errcode = '22023';
  end if;

  insert into public.fx_quota as q (user_id, used, quota_limit, window_start, updated_at)
  values (p_user_id, p_cost, p_default_limit, now(), now())
  on conflict (user_id) do update
     set used = case
                  when q.window_start + p_window <= now() then p_cost
                  else q.used + p_cost
                end,
         window_start = case
                          when q.window_start + p_window <= now() then now()
                          else q.window_start
                        end,
         updated_at = now()
   where (case
             when q.window_start + p_window <= now() then p_cost
             else q.used + p_cost
           end) <= q.quota_limit
  returning q.used into v_used;

  -- No row returned means the WHERE refused the write: quota exhausted, and the
  -- existing row is untouched. 0 is the denial signal.
  return coalesce(v_used, 0);
end;
$function$;

-- fx_settle_quota(p_user_id uuid, p_reserved bigint, p_actual bigint, p_window interval) language=plpgsql security_definer=True
CREATE OR REPLACE FUNCTION public.fx_settle_quota(p_user_id uuid, p_reserved bigint, p_actual bigint, p_window interval DEFAULT '1 day'::interval)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_used bigint;
begin
  if p_reserved <= 0 then
    raise exception 'fx_settle_quota: reserved must be positive, got %', p_reserved
      using errcode = '22023';
  end if;

  if p_actual < 0 then
    raise exception 'fx_settle_quota: actual must not be negative, got %', p_actual
      using errcode = '22023';
  end if;

  if p_window is null or p_window <= interval '0 seconds' then
    raise exception 'fx_settle_quota: window must be positive, got %', p_window
      using errcode = '22023';
  end if;

  update public.fx_quota as q
     set used = greatest(0, least(q.quota_limit, q.used - p_reserved + p_actual)),
         updated_at = now()
   where q.user_id = p_user_id
     and q.window_start + p_window > now()
  returning q.used into v_used;

  return coalesce(v_used, 0);
end;
$function$;

-- handle_updated_at() language=plpgsql security_definer=False
CREATE OR REPLACE FUNCTION public.handle_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin
  new.updated_at = now();
  return new;
end;
$function$;

-- is_org_member(org_id uuid) language=sql security_definer=True
CREATE OR REPLACE FUNCTION public.is_org_member(org_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select
    exists (
      select 1 from public.organizations o
      where o.id = org_id and o.owner_id = auth.uid()
    )
    or exists (
      select 1 from public.organization_members m
      where m.organization_id = org_id and m.user_id = auth.uid()
    );
$function$;

-- is_org_owner(org_id uuid) language=sql security_definer=True
CREATE OR REPLACE FUNCTION public.is_org_owner(org_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.organizations o
    where o.id = org_id and o.owner_id = auth.uid()
  );
$function$;

-- list_credential_providers() language=sql security_definer=True
CREATE OR REPLACE FUNCTION public.list_credential_providers()
 RETURNS TABLE(kind text, provider text, configured_at timestamp with time zone)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select c.kind, c.provider, c.updated_at
  from public.user_credentials c
  where c.user_id = auth.uid()
  order by c.kind, c.provider;
$function$;

-- list_credential_providers_for(p_user_id uuid) language=sql security_definer=True
CREATE OR REPLACE FUNCTION public.list_credential_providers_for(p_user_id uuid)
 RETURNS TABLE(kind text, provider text, configured_at timestamp with time zone)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select c.kind, c.provider, c.updated_at
  from public.user_credentials c
  where c.user_id = p_user_id
  order by c.kind, c.provider;
$function$;

-- pgmq_delete(queue_name text, msg_id bigint) language=sql security_definer=True
CREATE OR REPLACE FUNCTION public.pgmq_delete(queue_name text, msg_id bigint)
 RETURNS boolean
 LANGUAGE sql
 SECURITY DEFINER
AS $function$
    select pgmq.delete(queue_name, msg_id);
  $function$;

-- pgmq_metrics(queue_name text) language=sql security_definer=True
CREATE OR REPLACE FUNCTION public.pgmq_metrics(queue_name text)
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
AS $function$
    select row_to_json(pgmq.metrics(queue_name))::jsonb;
  $function$;

-- pgmq_read(queue_name text, vt integer, qty integer) language=sql security_definer=True
CREATE OR REPLACE FUNCTION public.pgmq_read(queue_name text, vt integer DEFAULT 30, qty integer DEFAULT 1)
 RETURNS TABLE(msg_id bigint, read_ct integer, enqueued_at timestamp with time zone, vt timestamp with time zone, message jsonb)
 LANGUAGE sql
 SECURITY DEFINER
AS $function$
    select msg_id, read_ct, enqueued_at, vt, message::jsonb
    from pgmq.read(queue_name, vt, qty);
  $function$;

-- pgmq_send(queue_name text, msg jsonb) language=sql security_definer=True
CREATE OR REPLACE FUNCTION public.pgmq_send(queue_name text, msg jsonb)
 RETURNS bigint
 LANGUAGE sql
 SECURITY DEFINER
AS $function$
    select pgmq.send(queue_name, msg);
  $function$;

-- pgmq_set_vt(queue_name text, msg_id bigint, vt integer) language=plpgsql security_definer=True
CREATE OR REPLACE FUNCTION public.pgmq_set_vt(queue_name text, msg_id bigint, vt integer)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
  begin
    perform pgmq.set_vt(queue_name, msg_id, vt);
  end;
  $function$;

-- Storage buckets (configuration only, no objects):
-- id=site-checkpoints name=site-checkpoints public=False file_size_limit=5242880 allowed_mime_types=None
-- Triggers in public schema: 0
-- Table grants: none returned to the read-only role (see header).
