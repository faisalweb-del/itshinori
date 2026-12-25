create policy sosial_baca on public.docs for select to anon, authenticated
using (split_part(path,'/',1) = 'social');
create policy sosial_tambah on public.docs for insert to authenticated
with check (split_part(path,'/',1) = 'social' and split_part(path,'/',2) = auth.uid()::text);
create policy sosial_ubah on public.docs for update to authenticated
using (split_part(path,'/',1) = 'social' and split_part(path,'/',2) = auth.uid()::text)
with check (split_part(path,'/',1) = 'social' and split_part(path,'/',2) = auth.uid()::text);
create policy sosial_hapus on public.docs for delete to authenticated
using (split_part(path,'/',1) = 'social' and split_part(path,'/',2) = auth.uid()::text);
