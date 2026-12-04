-- ARTSYndrome · 4 Des 2026
-- Foto profil Franki Indrasmoro (Pepeng) di /seniman/franki-indrasmoro.
-- File: public/seniman-franki-indrasmoro.jpg (potongan persegi dari foto acara Si Pemikir,
-- orang di sekitarnya tidak ikut). Jalankan SETELAH file ter-deploy ke artsyndrome.id.
update artists set photo_url = '/seniman-franki-indrasmoro.jpg' where slug = 'franki-indrasmoro';
select slug, name, photo_url from artists order by sort_order;
