-- ============================================================
-- 03_query.sql — 6 Query Bisnis Proyek PULIH v2.0
-- Jalankan setelah 01_skema.sql dan 02_data.sql
-- ============================================================

USE pulih_v2;

-- ------------------------------------------------------------
-- Query 1 (Uji Jalur ERD Lengkap: ADMIN -> NOTIFIKASI -> PENERIMA_NOTIFIKASI -> PASIEN)
-- Pertanyaan bisnis  : Notifikasi apa saja yang diterima pasien bernama 'Siti Aminah', lengkap dengan nama Admin pengirim, judul, kanal, dan status kirimnya, diurutkan dari yang terbaru?
-- Halaman atau fitur : Halaman Kotak Masuk Notifikasi Pasien & Detail Riwayat Admin
-- Teknik dipakai     : JOIN 4 tabel, WHERE, ORDER BY
-- Jumlah baris hasil : 3 baris
-- ------------------------------------------------------------
SELECT
    n.judul,
    n.pesan,
    n.kanal,
    a.nama AS nama_admin,
    nr.status_kirim,
    nr.dikirim_pada
FROM notification_recipients nr
JOIN notifications n ON nr.id_notifikasi = n.id
JOIN admins a ON n.id_admin = a.id
JOIN patients p ON nr.id_pasien = p.id
WHERE p.nama_lengkap = 'Siti Aminah'
ORDER BY nr.dikirim_pada DESC;

-- ------------------------------------------------------------
-- Query 2 (LEFT JOIN dengan IS NULL)
-- Pertanyaan bisnis  : Siapa saja pasien yang sudah terdaftar tetapi belum pernah menerima notifikasi sama sekali?
-- Halaman atau fitur : Dashboard Admin — Daftar Pasien Belum Dikirimi Notifikasi
-- Teknik dipakai     : LEFT JOIN, WHERE ... IS NULL
-- Jumlah baris hasil : 1 baris
-- ------------------------------------------------------------
SELECT
    p.id,
    p.nama_lengkap,
    p.kontak
FROM patients p
LEFT JOIN notification_recipients nr ON p.id = nr.id_pasien
WHERE nr.id IS NULL;

-- ------------------------------------------------------------
-- Query 3 (JOIN 3 tabel + WHERE IS NULL)
-- Pertanyaan bisnis  : Notifikasi mana saja yang sudah berhasil terkirim ('sent') tetapi belum dibaca oleh pasien (dibaca_pada IS NULL)?
-- Halaman atau fitur : Kotak Masuk Notifikasi Pasien (Penanda Belum Dibaca) & Monitoring Admin
-- Teknik dipakai     : JOIN 3 tabel, WHERE dengan IS NULL, ORDER BY
-- Jumlah baris hasil : 3 baris
-- ------------------------------------------------------------
SELECT
    p.nama_lengkap,
    n.judul,
    n.kanal,
    nr.dikirim_pada
FROM notification_recipients nr
JOIN notifications n ON nr.id_notifikasi = n.id
JOIN patients p ON nr.id_pasien = p.id
WHERE nr.status_kirim = 'sent'
  AND nr.dibaca_pada IS NULL
ORDER BY nr.dikirim_pada DESC;

-- ------------------------------------------------------------
-- Query 4 (GROUP BY dengan HAVING + Agregat COUNT)
-- Pertanyaan bisnis  : Admin mana saja yang sudah membuat dan mengirim lebih dari 1 notifikasi? Tampilkan nama admin dan jumlah notifikasinya, urut dari yang terbanyak.
-- Halaman atau fitur : Dashboard Admin — Rekap Aktivitas Pengiriman Notifikasi
-- Teknik dipakai     : JOIN, COUNT(), GROUP BY, HAVING, ORDER BY
-- Jumlah baris hasil : 2 baris
-- ------------------------------------------------------------
SELECT
    a.nama AS nama_admin,
    COUNT(n.id) AS total_notifikasi
FROM admins a
JOIN notifications n ON a.id = n.id_admin
GROUP BY a.id, a.nama
HAVING COUNT(n.id) > 1
ORDER BY total_notifikasi DESC;

-- ------------------------------------------------------------
-- Query 5 (Subquery dengan IN)
-- Pertanyaan bisnis  : Siapa saja pasien yang pernah menerima notifikasi melalui kanal 'telegram'?
-- Halaman atau fitur : Filter Penerima Notifikasi Telegram (Panel Admin)
-- Teknik dipakai     : Subquery dengan IN, JOIN, ORDER BY
-- Jumlah baris hasil : 3 baris
-- ------------------------------------------------------------
SELECT
    p.nama_lengkap,
    p.kontak
FROM patients p
WHERE p.id IN (
    SELECT nr.id_pasien
    FROM notification_recipients nr
    JOIN notifications n ON nr.id_notifikasi = n.id
    WHERE n.kanal = 'telegram'
)
ORDER BY p.nama_lengkap ASC;

-- ------------------------------------------------------------
-- Query 6 (JOIN 4 tabel untuk fitur Kirim Ulang Admin)
-- Pertanyaan bisnis  : Pengiriman notifikasi mana saja yang berstatus gagal ('failed'), lengkap dengan nama pasien, kontak, judul notifikasi, dan nama Admin pengirim agar dapat segera dikirim ulang?
-- Halaman atau fitur : Riwayat Pengiriman Admin — Daftar Notifikasi Gagal & Tombol Kirim Ulang
-- Teknik dipakai     : JOIN 4 tabel, WHERE, ORDER BY
-- Jumlah baris hasil : 2 baris
-- ------------------------------------------------------------
SELECT
    nr.id AS id_pengiriman,
    p.nama_lengkap,
    p.kontak,
    n.judul,
    n.kanal,
    a.nama AS dikirim_oleh
FROM notification_recipients nr
JOIN notifications n ON nr.id_notifikasi = n.id
JOIN admins a ON n.id_admin = a.id
JOIN patients p ON nr.id_pasien = p.id
WHERE nr.status_kirim = 'failed'
ORDER BY nr.id ASC;
