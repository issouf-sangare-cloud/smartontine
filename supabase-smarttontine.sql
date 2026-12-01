-- SmartTontine Pro : schéma Supabase
-- À exécuter une seule fois dans SQL Editor.
-- Les comptes utilisateurs sont créés dans Authentication > Users.
create extension if not exists pgcrypto;

create table if not exists public.smarttontine_access (
  workspace_id uuid not null,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','tresorier')),
  created_at timestamptz not null default now(),
  primary key (workspace_id,user_id)
);

create table if not exists public.smarttontine_sync (
  workspace_id uuid primary key,
  payload jsonb not null,
  version bigint not null default 1,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id)
);

alter table public.smarttontine_access enable row level security;
alter table public.smarttontine_sync enable row level security;

create or replace function public.smarttontine_is_member(p_workspace_id uuid)
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.smarttontine_access a
    where a.workspace_id = p_workspace_id and a.user_id = auth.uid()
  );
$$;

create or replace function public.smarttontine_can_write(p_workspace_id uuid)
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.smarttontine_access a
    where a.workspace_id = p_workspace_id
      and a.user_id = auth.uid()
      and a.role in ('admin','tresorier')
  );
$$;

drop policy if exists "Users read their own SmartTontine access" on public.smarttontine_access;
create policy "Users read their own SmartTontine access"
on public.smarttontine_access for select to authenticated
using (user_id = auth.uid());

drop policy if exists "Workspace members read shared data" on public.smarttontine_sync;
create policy "Workspace members read shared data"
on public.smarttontine_sync for select to authenticated
using (public.smarttontine_is_member(workspace_id));

drop policy if exists "Authorized users create shared data" on public.smarttontine_sync;
create policy "Authorized users create shared data"
on public.smarttontine_sync for insert to authenticated
with check (public.smarttontine_can_write(workspace_id));

drop policy if exists "Authorized users update shared data" on public.smarttontine_sync;
create policy "Authorized users update shared data"
on public.smarttontine_sync for update to authenticated
using (public.smarttontine_can_write(workspace_id))
with check (public.smarttontine_can_write(workspace_id));

create or replace function public.smarttontine_save(
  p_workspace_id uuid,
  p_payload jsonb,
  p_expected_version bigint
)
returns boolean
language plpgsql
security invoker
set search_path = public
as $$
declare affected integer;
begin
  if not public.smarttontine_can_write(p_workspace_id) then
    raise exception 'Accès refusé pour cet espace SmartTontine';
  end if;

  if p_expected_version = 0 then
    insert into public.smarttontine_sync(workspace_id,payload,version,updated_at,updated_by)
    values (p_workspace_id,p_payload,1,now(),auth.uid())
    on conflict (workspace_id) do nothing;
    get diagnostics affected = row_count;
    return affected = 1;
  else
    update public.smarttontine_sync
       set payload = p_payload,
           version = version + 1,
           updated_at = now(),
           updated_by = auth.uid()
     where workspace_id = p_workspace_id
       and version = p_expected_version;
    get diagnostics affected = row_count;
    return affected = 1;
  end if;
end;
$$;

grant select on public.smarttontine_access to authenticated;
grant select,insert,update on public.smarttontine_sync to authenticated;
grant execute on function public.smarttontine_is_member(uuid) to authenticated;
grant execute on function public.smarttontine_can_write(uuid) to authenticated;
grant execute on function public.smarttontine_save(uuid,jsonb,bigint) to authenticated;

-- Après avoir créé un utilisateur dans Authentication > Users,
-- récupérez son UUID et exécutez l'instruction d'association ci-dessous.
-- Remplacez ESPACE_UUID et UTILISATEUR_UUID par les UUID réels.
-- insert into public.smarttontine_access(workspace_id,user_id,role)
-- values ('ESPACE_UUID','UTILISATEUR_UUID','admin');
