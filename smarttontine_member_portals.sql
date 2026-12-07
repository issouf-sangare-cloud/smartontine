-- SmartTontine : espaces membres dynamiques protégés par code
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Ne jamais utiliser la clé service_role dans index.html.

create schema if not exists extensions;
create extension if not exists pgcrypto with schema extensions;

create table if not exists public.smarttontine_member_portals (
  id text primary key,
  workspace_id uuid not null,
  pin_hash text not null,
  pin_salt text not null,
  payload jsonb not null,
  group_name text,
  member_name text,
  updated_at timestamptz not null default now()
);

create index if not exists smarttontine_member_portals_workspace_idx
  on public.smarttontine_member_portals(workspace_id);

alter table public.smarttontine_member_portals enable row level security;
revoke all on public.smarttontine_member_portals from anon, authenticated;

create table if not exists public.smarttontine_member_portal_attempts (
  portal_id text primary key,
  failures integer not null default 0,
  locked_until timestamptz
);
alter table public.smarttontine_member_portal_attempts enable row level security;
revoke all on public.smarttontine_member_portal_attempts from anon, authenticated;

-- Publication réservée à un compte déjà autorisé dans smarttontine_access.
create or replace function public.smarttontine_publish_member_portals(
  p_workspace_id uuid,
  p_portals jsonb
) returns boolean
language plpgsql
security definer
set search_path = public, extensions
as $$
declare item jsonb;
begin
  if auth.uid() is null or not exists (
    select 1 from public.smarttontine_access a
    where a.workspace_id = p_workspace_id and a.user_id = auth.uid()
  ) then
    raise exception 'Accès non autorisé à cet espace';
  end if;

  if jsonb_typeof(p_portals) <> 'array' then
    raise exception 'Liste des espaces membres invalide';
  end if;

  for item in select value from jsonb_array_elements(p_portals)
  loop
    if coalesce(item->>'id','') = ''
       or coalesce(item->>'pin_hash','') = ''
       or coalesce(item->>'pin_salt','') = ''
       or item->'payload' is null then
      raise exception 'Données espace membre incomplètes';
    end if;

    insert into public.smarttontine_member_portals
      (id, workspace_id, pin_hash, pin_salt, payload, group_name, member_name, updated_at)
    values
      (item->>'id', p_workspace_id, lower(item->>'pin_hash'), item->>'pin_salt',
       item->'payload', item->>'group_name', item->>'member_name', now())
    on conflict (id) do update set
      workspace_id = excluded.workspace_id,
      pin_hash = excluded.pin_hash,
      pin_salt = excluded.pin_salt,
      payload = excluded.payload,
      group_name = excluded.group_name,
      member_name = excluded.member_name,
      updated_at = now();
  end loop;
  return true;
end;
$$;

-- Lecture publique uniquement après vérification du code.
-- 5 échecs consécutifs bloquent le lien pendant 15 minutes.
create or replace function public.smarttontine_member_portal(
  p_portal_id text,
  p_pin text
) returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  rec public.smarttontine_member_portals%rowtype;
  att public.smarttontine_member_portal_attempts%rowtype;
begin
  if p_pin is null or p_pin !~ '^[0-9]{4}$' then
    return null;
  end if;

  select * into rec from public.smarttontine_member_portals
    where id = p_portal_id;
  if not found then
    return null;
  end if;

  insert into public.smarttontine_member_portal_attempts(portal_id)
    values (p_portal_id) on conflict (portal_id) do nothing;
  select * into att from public.smarttontine_member_portal_attempts
    where portal_id = p_portal_id for update;

  if att.locked_until is not null and att.locked_until > now() then
    return null;
  end if;

  if lower(encode(extensions.digest(convert_to(rec.pin_salt || ':' || p_pin, 'UTF8'),'sha256'),'hex')) <> lower(rec.pin_hash) then
    update public.smarttontine_member_portal_attempts
      set failures = case when failures >= 4 then 0 else failures + 1 end,
          locked_until = case when failures >= 4 then now() + interval '15 minutes' else null end
      where portal_id = p_portal_id;
    return null;
  end if;

  update public.smarttontine_member_portal_attempts
    set failures = 0, locked_until = null
    where portal_id = p_portal_id;

  return jsonb_build_object('payload', rec.payload, 'pin_salt', rec.pin_salt);
end;
$$;

revoke all on function public.smarttontine_publish_member_portals(uuid,jsonb) from public, anon;
grant execute on function public.smarttontine_publish_member_portals(uuid,jsonb) to authenticated;
revoke all on function public.smarttontine_member_portal(text,text) from public;
grant execute on function public.smarttontine_member_portal(text,text) to anon, authenticated;
