-- Jalankan SETELAH simpel55.sql
create function is_bk() returns boolean language sql security definer set search_path = public stable as
$$ select exists (select 1 from users where id = auth.uid() and role = 'Guru BK') $$;
create table siswa (id bigint generated always as identity primary key, tahun_ajaran text not null, nis text, nisn text, nama text not null, jk text, kelas text, tempat_lahir text, tanggal_lahir date, alamat text, ortu text, hp text, status text);
create table bk (id bigint generated always as identity primary key, tanggal date not null, nama text not null, kelas text, layanan text, uraian text, tindak_lanjut text);
create table bos (id bigint generated always as identity primary key, tahun text not null, jenis text not null, tanggal date not null, uraian text not null, jumlah numeric not null check (jumlah >= 0), keterangan text);

alter table siswa enable row level security;
create policy baca on siswa for select to authenticated using (is_staf());
create policy tambah on siswa for insert to authenticated with check (is_staf());
create policy ubah on siswa for update to authenticated using (is_staf()) with check (is_staf());
create policy hapus on siswa for delete to authenticated using (is_admin());
alter table bk enable row level security;
create policy khusus_bk on bk for all to authenticated using (is_bk()) with check (is_bk());
alter table bos enable row level security;
create policy baca on bos for select to authenticated using (is_staf());
create policy kelola on bos for all to authenticated using (is_admin()) with check (is_admin());
grant select, insert, update, delete on siswa, bk, bos to authenticated;

create function daftar_akun() returns table(email text, role text) language sql security definer set search_path = public stable as
$$ select a.email::text, u.role from users u join auth.users a on a.id = u.id where u.role in ('Guru','Guru BK') and is_admin() order by 1 $$;
create function atur_bk(p_email text, p_bk boolean) returns void language plpgsql security definer set search_path = public as $$
begin
  if not is_admin() then raise exception 'Khusus admin'; end if;
  update users set role = case when p_bk then 'Guru BK' else 'Guru' end
  where role in ('Guru','Guru BK') and id in (select id from auth.users where email = p_email);
end $$;
create or replace function cabut_akses_guru(p_email text) returns void language plpgsql security definer set search_path = public as $$
begin
  if not is_admin() then raise exception 'Khusus admin'; end if;
  delete from users where role in ('Guru','Guru BK') and id in (select id from auth.users where email = p_email);
end $$;
