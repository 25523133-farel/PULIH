-- ============================================================
-- 03_query.sql — 6 Query Bisnis Database pustakauii
-- Pastikan 02_data.sql (Lampiran P21) sudah dijalankan dulu
-- pada database pustakauii agar tabel terisi data.
-- ============================================================

USE pustakauii;

-- ------------------------------------------------------------
-- Query 1
-- Pertanyaan bisnis  : Buku apa saja yang sedang dipinjam dan belum dikembalikan? Tampilkan judul buku, nama anggota peminjam, dan tanggal jatuh tempo, urutkan dari tanggal jatuh tempo terdekat.
-- Halaman atau fitur : Halaman Daftar Peminjaman Aktif (Petugas Perpustakaan)
-- Teknik dipakai     : JOIN 4 tabel, WHERE ... IS NULL, ORDER BY
-- Jumlah baris hasil : 2 baris
-- ------------------------------------------------------------
SELECT
    b.judul,
    a.nama AS nama_anggota,
    p.tanggal_jatuh_tempo
FROM detail_peminjaman dp
JOIN peminjaman p ON dp.peminjaman_id = p.peminjaman_id
JOIN anggota a ON p.anggota_id = a.anggota_id
JOIN buku b ON dp.buku_id = b.buku_id
WHERE dp.tanggal_kembali IS NULL
ORDER BY p.tanggal_jatuh_tempo ASC;

-- ------------------------------------------------------------
-- Query 2
-- Pertanyaan bisnis  : Buku apa saja yang belum pernah dipinjam sama sekali?
-- Halaman atau fitur : Laporan Evaluasi Koleksi — Daftar Buku Belum Pernah Dipinjam
-- Teknik dipakai     : LEFT JOIN, WHERE ... IS NULL
-- Jumlah baris hasil : 2 baris
-- ------------------------------------------------------------
SELECT
    b.buku_id,
    b.isbn,
    b.judul
FROM buku b
LEFT JOIN detail_peminjaman dp ON b.buku_id = dp.buku_id
WHERE dp.peminjaman_id IS NULL;

-- ------------------------------------------------------------
-- Query 3
-- Pertanyaan bisnis  : Berapa total denda setiap anggota yang memiliki denda lebih dari 0? Tampilkan nama anggota dan total denda, urutkan dari yang terbesar.
-- Halaman atau fitur : Halaman Rekap Denda Anggota (Kasir / Petugas Perpustakaan)
-- Teknik dipakai     : JOIN 3 tabel, SUM(), GROUP BY, HAVING, ORDER BY
-- Jumlah baris hasil : 3 baris
-- ------------------------------------------------------------
SELECT
    a.nama AS nama_anggota,
    SUM(dp.denda) AS total_denda
FROM anggota a
JOIN peminjaman p ON a.anggota_id = p.anggota_id
JOIN detail_peminjaman dp ON p.peminjaman_id = dp.peminjaman_id
GROUP BY a.anggota_id, a.nama
HAVING SUM(dp.denda) > 0
ORDER BY total_denda DESC;

-- ------------------------------------------------------------
-- Query 4
-- Pertanyaan bisnis  : Siapa saja anggota yang sudah terdaftar tetapi belum memiliki kartu perpustakaan?
-- Halaman atau fitur : Halaman Penerbitan Kartu Anggota Baru
-- Teknik dipakai     : LEFT JOIN, WHERE ... IS NULL
-- Jumlah baris hasil : 2 baris
-- ------------------------------------------------------------
SELECT
    a.anggota_id,
    a.nim,
    a.nama
FROM anggota a
LEFT JOIN kartu k ON a.anggota_id = k.anggota_id
WHERE k.kartu_id IS NULL;

-- ------------------------------------------------------------
-- Query 5
-- Pertanyaan bisnis  : Buku mana saja yang memiliki jumlah eksemplar di atas rata-rata seluruh buku?
-- Halaman atau fitur : Dashboard Koleksi — Daftar Buku dengan Stok di Atas Rata-Rata
-- Teknik dipakai     : Subquery dengan AVG(), ORDER BY
-- Jumlah baris hasil : 2 baris
-- ------------------------------------------------------------
SELECT
    buku_id,
    judul,
    jumlah_eksemplar
FROM buku
WHERE jumlah_eksemplar > (
    SELECT AVG(jumlah_eksemplar)
    FROM buku
)
ORDER BY jumlah_eksemplar DESC;

-- ------------------------------------------------------------
-- Query 6
-- Pertanyaan bisnis  : Pengarang mana yang bukunya paling sering dipinjam? Tampilkan nama pengarang dan jumlah kali dipinjam, urutkan dari yang terbanyak.
-- Halaman atau fitur : Halaman Statistik Pengarang Terpopuler
-- Teknik dipakai     : JOIN 3 tabel, COUNT(), GROUP BY, ORDER BY
-- Jumlah baris hasil : 6 baris
-- ------------------------------------------------------------
SELECT
    pg.nama AS nama_pengarang,
    COUNT(dp.buku_id) AS jumlah_dipinjam
FROM pengarang pg
JOIN buku_pengarang bp ON pg.pengarang_id = bp.pengarang_id
JOIN detail_peminjaman dp ON bp.buku_id = dp.buku_id
GROUP BY pg.pengarang_id, pg.nama
ORDER BY jumlah_dipinjam DESC;
