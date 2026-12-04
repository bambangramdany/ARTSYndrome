-- ARTSYndrome · 4 Des 2026
-- Pameran Raina di Galeri TOKONOMA, 5–19 Desember 2026: profil seniman + buku tamu sendiri.
--
-- Jalankan di Supabase: SQL Editor › New query › tempel › Run. Ganti [KURUNG] dulu.
-- Bagian 1 dan 2 boleh dijalankan terpisah. Keduanya menolak jalan (error) bila masih ada
-- [KURUNG] di isian wajib, supaya teks kurung tidak tampil di tablet buku tamu atau website.
--
-- Setelah Bagian 1 dijalankan:
--   • QR yang tertempel (artsyndrome.id/bukutamu) otomatis membuka buku tamu Raina:
--     mulai hari ini (pameran mulai ≤7 hari lagi, selama tidak ada pameran lain yang sedang
--     berjalan), dan pasti sejak Sabtu 5 Des. Tidak perlu ubah env Vercel atau cetak ulang QR.
--   • Admin › Tamu dan Admin › Laporan otomatis punya folder sendiri untuk pameran ini.
--     Isian uji sebelum 5 Des tercatat sebagai "Di luar masa pameran"; hapus setelah uji.
--   • Buku tamu tertutup otomatis setelah 20 Des (H+1).

-- ── Bagian 1: seniman (profil belum tampil) + pameran (tampil) + buku tamu ──
do $$
declare
  v_name     text := '[NAMA RAINA SEPERTI DI KATALOG]';  -- nama yang tampil, contoh: 'Raina ...'
  v_title    text := '[JUDUL PAMERAN]';
  v_opening  text := 'Sabtu, 5 Desember 2026, 10.00 WIB – selesai';  -- sementara: jam buka TOKONOMA
  v_open_at  timestamptz := '2026-12-05 10:00+07';  -- untuk "Simpan ke kalender"
  v_tampil   boolean := true;      -- tampil di beranda dan /pameran (disetujui 4 Des)
  v_artist_slug text := 'raina';         -- alamat profil: artsyndrome.id/seniman/raina
  v_ex_slug     text := 'raina-tokonoma-2026';
  v_ref exhibitions%rowtype;
  v_artist_id uuid;
begin
  if concat_ws(' ', v_name, v_title, v_opening) like '%[%' then
    raise exception 'Masih ada [KURUNG] di Bagian 1. Ganti dulu sebelum Run.';
  end if;

  -- Tempat, alamat, akun Instagram, dan kontak privasi disalin dari Si Pemikir (sama-sama TOKONOMA).
  select * into v_ref from exhibitions where slug = 'si-pemikir';

  insert into artists (slug, name, published, sort_order)
  values (v_artist_slug, v_name, false, 2)
  on conflict (slug) do update set name = excluded.name
  returning id into v_artist_id;

  insert into exhibitions (slug, title, artist, artist_id, venue, address, opening_label, opening_at,
                           starts_on, ends_on, instagram, privacy_contact, published)
  values (v_ex_slug, v_title, v_name, v_artist_id, v_ref.venue, v_ref.address, v_opening, v_open_at,
          '2026-12-05', '2026-12-19', v_ref.instagram, v_ref.privacy_contact, v_tampil)
  on conflict (slug) do nothing;
end $$;

-- Cek hasil:
select slug, title, artist, venue, starts_on, ends_on, published from exhibitions order by starts_on desc nulls last;

-- Catatan: bila baris pameran 23 Nov (file 2026-11-24) pernah dijalankan dengan ends_on kosong,
-- ia tetap dianggap "berjalan" sampai hari ini. Mulai 5 Des Raina tetap terpilih (mulai lebih akhir).
-- Bila pameran itu memang selesai 4 Des, rapikan dengan:
-- update exhibitions set ends_on = '2026-12-04' where starts_on = '2026-11-23' and ends_on is null;


-- ── Bagian 2: isi profil lalu tampilkan di /seniman/raina ──
-- Jalankan setelah biografi tersedia. Paragraf bio dipisah baris kosong.
do $$
declare
  v_short text := '[1–2 KALIMAT UNTUK KARTU SENIMAN]';
  v_bio   text := $bio$[PROFIL LENGKAP RAINA. PARAGRAF DIPISAH BARIS KOSONG.]$bio$;
  v_ig    text := '[@akun_instagram_raina]';
  v_photo text := null;  -- tautan foto (opsional), contoh: '/seniman-raina.jpg' bila file ditaruh di public/
  v_desc  text := null;  -- deskripsi pameran untuk /pameran/raina-tokonoma-2026 (opsional)
begin
  if concat_ws(' ', v_short, v_bio, v_ig, v_desc) like '%[%' then
    raise exception 'Masih ada [KURUNG] di Bagian 2. Ganti dulu sebelum Run.';
  end if;
  update artists set short_bio = v_short, bio = v_bio, instagram = v_ig,
                     photo_url = coalesce(v_photo, photo_url), published = true
  where slug = 'raina';
  if v_desc is not null then
    update exhibitions set description = v_desc where slug = 'raina-tokonoma-2026';
  end if;
end $$;
