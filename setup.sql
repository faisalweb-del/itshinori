create table public.docs (
  path text primary key,
  col text generated always as (regexp_replace(path, '/[^/]+$', '')) stored,
  data jsonb not null default '{}'
);
create index on public.docs (col);
create table public.admins (id uuid primary key references auth.users on delete cascade);
alter table public.docs enable row level security;
alter table public.admins enable row level security;

create function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as
$$ select exists(select 1 from public.admins where id = auth.uid()) $$;

grant usage on schema public to anon, authenticated;
grant select on public.docs to anon, authenticated;
grant insert, update, delete on public.docs to authenticated;
grant execute on function public.is_admin() to anon, authenticated;

create policy baca on public.docs for select to anon, authenticated using (
  split_part(path,'/',1) in ('templates','reviews')
  or public.is_admin()
  or (split_part(path,'/',1) = 'chats' and split_part(path,'/',2) = auth.uid()::text));

create policy tambah on public.docs for insert to authenticated with check (
  public.is_admin()
  or (split_part(path,'/',1) in ('chats','reviews') and split_part(path,'/',2) = auth.uid()::text));

create policy ubah on public.docs for update to authenticated
using (public.is_admin() or (split_part(path,'/',1) in ('chats','reviews') and split_part(path,'/',2) = auth.uid()::text))
with check (public.is_admin() or (split_part(path,'/',1) in ('chats','reviews') and split_part(path,'/',2) = auth.uid()::text));

create policy hapus on public.docs for delete to authenticated using (public.is_admin());

alter publication supabase_realtime add table public.docs;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('templates', 'templates', true, 33554432, array['video/mp4','video/webm']);
create policy video_tambah on storage.objects for insert to authenticated
  with check (bucket_id = 'templates' and public.is_admin());
create policy video_lihat on storage.objects for select to authenticated
  using (bucket_id = 'templates' and public.is_admin());
create policy video_hapus on storage.objects for delete to authenticated
  using (bucket_id = 'templates' and public.is_admin());
