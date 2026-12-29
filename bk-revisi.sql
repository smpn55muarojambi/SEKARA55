drop policy if exists khusus_bk on bk;
create policy bk_baca on bk for select to authenticated using (is_staf());
create policy bk_tambah on bk for insert to authenticated with check (is_bk());
create policy bk_ubah on bk for update to authenticated using (is_bk()) with check (is_bk());
create policy bk_hapus on bk for delete to authenticated using (is_admin());
