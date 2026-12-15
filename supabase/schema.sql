-- Banii sau Viața: schema pentru sincronizare
-- Rulează o singură dată în Supabase: SQL Editor → New query → lipește → Run.

create table if not exists public.records (
  user_id    uuid        not null default auth.uid() references auth.users(id) on delete cascade,
  id         text        not null,
  kind       text        not null,              -- tx, cat, rec, acc, eval, set
  data       jsonb       not null default '{}',
  updated_at timestamptz not null,              -- ora modificării pe dispozitiv
  deleted    boolean     not null default false,
  synced_at  timestamptz not null default clock_timestamp(), -- ora la care a ajuns pe server
  primary key (user_id, id)
);
create index if not exists records_user_synced on public.records (user_id, synced_at);

-- Fiecare utilizator își vede și modifică doar propriile date
alter table public.records enable row level security;
drop policy if exists "records_select" on public.records;
drop policy if exists "records_insert" on public.records;
drop policy if exists "records_update" on public.records;
drop policy if exists "records_delete" on public.records;
create policy "records_select" on public.records for select to authenticated using ((select auth.uid()) = user_id);
create policy "records_insert" on public.records for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "records_update" on public.records for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "records_delete" on public.records for delete to authenticated using ((select auth.uid()) = user_id);
revoke all on public.records from anon;
grant select, insert, update, delete on public.records to authenticated;

-- Câștigă ultima modificare: o versiune mai veche nu suprascrie una mai nouă
create or replace function public.records_touch() returns trigger
language plpgsql set search_path = '' as $$
begin
  if tg_op = 'UPDATE' and new.updated_at < old.updated_at then
    return null;  -- ignoră scrierea mai veche
  end if;
  new.synced_at := clock_timestamp();
  return new;
end $$;

drop trigger if exists records_touch on public.records;
create trigger records_touch before insert or update on public.records
for each row execute function public.records_touch();
