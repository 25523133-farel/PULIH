-- ============================================================
-- 02_data.sql — Data Contoh PULIH v2.0 (Fokus Notifikasi)
-- Jalankan setelah 01_skema.sql pada basis data kosong.
-- Tabel utama >= 5 baris, tabel jembatan >= 8 baris,
-- mencakup data tanpa pasangan & kolom opsional bernilai NULL.
-- ============================================================

USE pulih_v2;

-- 1. Data ADMIN (5 baris; Admin id=5 sengaja belum pernah mengirim notifikasi)
INSERT INTO admins (id, nama, email, kata_sandi) VALUES
(1, 'Rina Kusuma', 'rina.admin@pulih.id', '$2y$10$hashadmin1'),
(2, 'Budi Santoso', 'budi.admin@pulih.id', '$2y$10$hashadmin2'),
(3, 'Dewi Kartika', 'dewi.admin@pulih.id', '$2y$10$hashadmin3'),
(4, 'Hendra Wijaya', 'hendra.admin@pulih.id', '$2y$10$hashadmin4'),
(5, 'Sari Melati', 'sari.admin@pulih.id', '$2y$10$hashadmin5');

-- 2. Data PASIEN (6 baris; Pasien id=6 sengaja belum pernah menerima notifikasi)
INSERT INTO patients (id, nama_lengkap, tanggal_lahir, kontak) VALUES
(1, 'Siti Aminah', '1958-04-12', 'tg_6281110001'),
(2, 'Slamet Raharjo', '1955-08-21', 'tg_6281110002'),
(3, 'Marni Sulastri', '1961-02-09', '081234560003'),
(4, 'Ahmad Dahlan', '1959-11-30', 'tg_6281110004'),
(5, 'Kartini Widodo', '1963-06-17', '081234560005'),
(6, 'Wagiman Hadi', '1957-09-05', '081234560006');

-- 3. Data AKUN_PASIEN (6 baris; id=6 berstatus inactive dengan diaktivasi_pada = NULL)
INSERT INTO patient_accounts (id, id_pasien, username, kata_sandi, status, diaktivasi_pada) VALUES
(1, 1, 'siti.aminah', '$2y$10$hashpasien1', 'active', '2026-12-01 08:15:00'),
(2, 2, 'slamet.raharjo', '$2y$10$hashpasien2', 'active', '2026-12-01 09:00:00'),
(3, 3, 'marni.sulastri', '$2y$10$hashpasien3', 'active', '2026-12-02 10:20:00'),
(4, 4, 'ahmad.dahlan', '$2y$10$hashpasien4', 'active', '2026-12-02 11:05:00'),
(5, 5, 'kartini.widodo', '$2y$10$hashpasien5', 'active', '2026-12-03 08:40:00'),
(6, 6, 'wagiman.hadi', '$2y$10$hashpasien6', 'inactive', NULL);

-- 4. Data NOTIFIKASI (6 baris; dikirim oleh Admin 1, 2, 3, 4)
INSERT INTO notifications (id, id_admin, judul, pesan, kanal, dibuat_pada) VALUES
(1, 1, 'Pengingat Minum Obat Pagi', 'Selamat pagi Bapak/Ibu, jangan lupa minum obat rutin setelah sarapan.', 'telegram', '2026-12-04 07:00:00'),
(2, 1, 'Pengingat Cek Tekanan Darah', 'Mohon luangkan waktu untuk mengecek tekanan darah minggu ini di puskesmas.', 'web', '2026-12-05 08:30:00'),
(3, 2, 'Info Senam Lansia Sabtu', 'Senam lansia sehat akan diadakan hari Sabtu pukul 07.00 WIB di halaman poli.', 'telegram', '2026-12-05 14:00:00'),
(4, 2, 'Pengingat Obat Malam', 'Jangan lupa minum obat malam sebelum beristirahat. Semoga sehat selalu.', 'web', '2026-12-06 19:00:00'),
(5, 3, 'Pengingat Pengambilan Obat', 'Obat rutin bulan Desember sudah dapat diambil di loket farmasi.', 'telegram', '2026-12-07 09:15:00'),
(6, 4, 'Pemberitahuan Jam Layanan', 'Hari Jumat layanan buka pukul 08.00 sampai 11.30 WIB.', 'web', '2026-12-07 13:00:00');

-- 5. Data PENERIMA_NOTIFIKASI (10 baris; tabel jembatan M:N)
-- Mencakup: status sent (sudah dibaca & belum dibaca/dibaca_pada NULL) serta status failed (dikirim_pada NULL)
INSERT INTO notification_recipients (id, id_notifikasi, id_pasien, status_kirim, dikirim_pada, dibaca_pada) VALUES
(1, 1, 1, 'sent', '2026-12-04 07:01:00', '2026-12-04 07:15:00'),
(2, 1, 2, 'sent', '2026-12-04 07:01:00', NULL),
(3, 2, 1, 'sent', '2026-12-05 08:31:00', '2026-12-05 09:00:00'),
(4, 2, 3, 'sent', '2026-12-05 08:31:00', NULL),
(5, 3, 1, 'sent', '2026-12-05 14:02:00', '2026-12-05 15:10:00'),
(6, 3, 4, 'failed', NULL, NULL),
(7, 4, 2, 'sent', '2026-12-06 19:01:00', '2026-12-06 19:30:00'),
(8, 4, 5, 'sent', '2026-12-06 19:01:00', NULL),
(9, 5, 4, 'sent', '2026-12-07 09:16:00', '2026-12-07 10:00:00'),
(10, 6, 3, 'failed', NULL, NULL);
