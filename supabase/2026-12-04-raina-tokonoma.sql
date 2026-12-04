-- ARTSYndrome · 4 Des 2026
-- Love & Imagination, showcase Tanzilal Azizie di Upflor Tokonoma, 5–19 Desember 2026:
-- profil seniman (/seniman/tanzilal-azizie) + pameran (/pameran/love-and-imagination) + buku tamu.
--
-- Sumber isi: postingan Instagram @rainainvasion / @tokonoma_jkt (22 Nov 2026, 5 slide + caption).
-- Jam pembukaan sementara mengikuti jam buka TOKONOMA; ubah opening_label/opening_at bila
-- jam resmi keluar. Foto profil = potongan ilustrasi poster (public/seniman-tanzilal-azizie.jpg);
-- poster = public/poster-love-and-imagination.jpg. Kedua file harus sudah ter-deploy (main) sebelum Run.
--
-- Jalankan di Supabase: SQL Editor › New query › tempel › Run. Aman dijalankan ulang.
--
-- Setelah dijalankan:
--   • QR yang tertempel (artsyndrome.id/bukutamu) membuka buku tamu Love & Imagination,
--     mulai hari ini (pameran mulai ≤7 hari lagi, selama tidak ada pameran lain yang tercatat
--     sedang berjalan), dan pasti sejak Sabtu 5 Des. Tidak perlu ubah Vercel atau cetak ulang QR.
--   • Admin › Tamu dan Admin › Laporan otomatis punya folder sendiri untuk pameran ini.
--     Isian uji sebelum 5 Des tercatat "Di luar masa pameran"; hapus setelah uji.
--   • Buku tamu tertutup otomatis setelah 20 Des (H+1).

do $$
declare
  v_ref exhibitions%rowtype;
  v_artist_id uuid;
begin
  -- Alamat, akun Instagram ARTSYndrome, dan kontak privasi disalin dari baris Si Pemikir
  -- (sama-sama di TOKONOMA). Cek: bila Upflor beralamat lain, ubah kolom address setelahnya.
  select * into v_ref from exhibitions where slug = 'si-pemikir';

  -- 4 Des: senimannya Tanzilal Azizie; Raina adalah tokoh ciptaannya. Bila versi "Raina Pulang"
  -- sempat dijalankan, barisnya dikembalikan ke slug tanzilal-azizie (bukan diduplikasi).
  update artists set slug = 'tanzilal-azizie' where slug = 'raina-pulang'
    and not exists (select 1 from artists where slug = 'tanzilal-azizie');

  insert into artists (slug, name, alias, short_bio, bio, instagram, photo_url, sort_order, published)
  values (
    'tanzilal-azizie', 'Tanzilal Azizie', null,
    'Penulis, pembuat film, dan ilustrator. Pencipta Raina Pulang dan Raina Invasion, dua IP tempat tokoh Raina lahir dan tumbuh.',
    $bio$Tanzilal Azizie, akrab disapa Ilal, adalah penulis, pembuat film, dan ilustrator. Ia lulus dari Institut Seni Budaya Indonesia (ISBI) Bandung, jurusan Film dan Televisi, pada 2021.

Pada 2020 Ilal membuat IP Raina Pulang yang berfokus pada tulisan pengembangan diri. Buku pertamanya, Jangan Jadi Manusia, Kucing Aja!, terbit bersama Transmedia Pustaka pada 2022.

Akhir 2024 ia menjadi direktur pameran WPAP Exhibition: Home Calling, yang diresmikan oleh Wedha Abdul Rasyid.

Pada 2025 Ilal memperkenalkan Raina Invasion, IP saudara Raina Pulang yang berfokus pada ilustrasi dan pengembangan karakter Raina.

Desember 2026 ia menggelar Love & Imagination di Upflor Tokonoma, Jakarta Selatan: peluncuran buku keduanya, Love Hurt Repeat, The First Invasion sebagai pameran perdana Raina Invasion, dan sesi langsung EP Tembang Goyang bersama DJ Aleera.$bio$,
    '@rainapulang', '/seniman-tanzilal-azizie.jpg', 2, true
  )
  on conflict (slug) do update set
    name = excluded.name, alias = excluded.alias, short_bio = excluded.short_bio,
    bio = excluded.bio, instagram = excluded.instagram, photo_url = excluded.photo_url,
    published = excluded.published
  returning id into v_artist_id;

  insert into exhibitions (slug, title, artist, artist_id, venue, address, opening_label, opening_at,
                           starts_on, ends_on, instagram, privacy_contact, published, poster_url, description)
  values (
    'love-and-imagination', 'Love & Imagination', 'Tanzilal Azizie', v_artist_id,
    'Upflor Tokonoma', v_ref.address,
    'Sabtu, 5 Desember 2026, 10.00 WIB – selesai', '2026-12-05 10:00+07',
    '2026-12-05', '2026-12-19', v_ref.instagram, v_ref.privacy_contact, true,
    '/poster-love-and-imagination.jpg',
    $desc$Love & Imagination adalah showcase Tanzilal Azizie yang memadukan peluncuran buku, pameran ilustrasi, dan sesi musik langsung. Masuk gratis.

Peluncuran buku Love Hurt Repeat. Setelah Jangan Jadi Manusia, Kucing Aja! (2022), Tanzilal Azizie menghadirkan buku keduanya, dipersembahkan Raina Pulang dan Transmedia Pustaka. Buku ini mengingatkan bahwa cinta tidak selalu harus sentimental atau melankolis; kadang kita cukup menertawakannya. Lewat humor, ironi, dan pengalaman sehari-hari, buku ini menjelajahi cara cinta membentuk, melukai, dan membawa kegembiraan tak terduga.

The First Invasion, pameran perdana Raina Invasion: 20 ilustrasi bertema cinta dan imajinasi yang merespons Love Hurt Repeat. Tujuh karya merupakan kolaborasi dengan tujuh ilustrator dari lima negara: Twofeetcat (Thailand), Tree Salonga (Filipina), Nadeshiko09 (Jepang), Ugldorable (Singapura), serta Sundate Stories, Sama Jeyan, dan Intoeasy (Indonesia). Dari kelembutan hingga patah hati, dari keterhubungan hingga kerinduan, setiap karya menawarkan tafsir berbeda tentang arti mencintai dan menjadi manusia.

Tembang Goyang Live Session, 5 Desember. EP Raina Invasion bersama DJ Aleera, berisi tiga lagu orisinal dan satu intro, dibawakan langsung di Upflor Tokonoma.$desc$
  )
  on conflict (slug) do update set
    title = excluded.title, artist = excluded.artist, artist_id = excluded.artist_id,
    venue = excluded.venue, opening_label = excluded.opening_label, opening_at = excluded.opening_at,
    starts_on = excluded.starts_on, ends_on = excluded.ends_on,
    published = excluded.published, poster_url = excluded.poster_url, description = excluded.description;
end $$;

-- Cek hasil:
select e.slug, e.title, e.venue, e.starts_on, e.ends_on, e.published, a.slug as seniman, a.published as profil_tampil
from exhibitions e left join artists a on a.id = e.artist_id
order by e.starts_on desc nulls last;

-- Catatan: bila baris pameran 23 Nov (file 2026-11-24) pernah dijalankan dengan ends_on kosong,
-- ia dianggap "berjalan" terus: hari ini dan mulai 20 Des QR mengarah ke pameran itu.
-- Isi tanggal selesainya yang sebenarnya, contoh:
-- update exhibitions set ends_on = '2026-12-04' where starts_on = '2026-11-23' and ends_on is null;
