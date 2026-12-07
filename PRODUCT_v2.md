# PULIH — Product Context (v2.0 — Fokus Notifikasi)

> Disusun dari [PRD_PULIH_v2.0.md](file:///Users/didarmuktafabillah/Documents/EXPOsmt3/PULIH/PRD_PULIH_v2.0.md) versi 2.0 (8 Desember 2026).

## Produk
Aplikasi web sederhana untuk **pengiriman dan penerimaan notifikasi pengingat** bagi pasien Penyakit Tidak Menular (PTM).

Demi efisiensi waktu pengerjaan tugas di bulan Desember 2026, ruang lingkup diringkas total — **tidak ada fitur booking, jadwal kontrol, nomor antrean, verifikasi kehadiran, riwayat medis, maupun rujukan**. Sistem hanya berfokus pada alur inti berikut:

1. **Daftar & Aktivasi Akun Pasien:** Pasien mendaftar dan langsung dibuatkan akun aktif (`active`) siap pakai.
2. **Login Pasien (Akun Aktivasi):** Pasien login menggunakan akun hasil aktivasi tersebut untuk langsung masuk ke halaman notifikasi.
3. **Kirim Notifikasi (Admin → Pasien):** Admin login ke panel Admin, memilih pasien yang sudah aktif, menulis atau memilih template pesan pengingat, mengirim notifikasi ke pasien (via Web / Telegram), dan memantau status pengiriman (`Terkirim` / `Gagal`) beserta tombol kirim ulang.
4. **Terima Notifikasi (Pasien):** Pasien yang sudah login cukup menerima dan membaca notifikasi dari Admin dengan tampilan huruf besar yang sederhana, tanpa menu lain yang membingungkan.

## Pengguna Utama
- **Pasien PTM (prioritas orang tua / lansia):** Daftar & aktivasi akun, login, lalu menerima notifikasi.
- **Admin:** Melihat daftar pasien aktif dan mengirim notifikasi ke pasien.

## Prinsip Pengalaman
- **Alur Pasien Super Ringkas:** Daftar & Aktivasi Akun → Login → **Langsung Kotak Masuk Notifikasi** (pesan terbaru paling atas, tanpa menu booking/kontrol).
- Huruf besar (`Atkinson Hyperlegible`), kontras tinggi, tombol jelas, dan bahasa sehari-hari.
- **Panel Admin Ringkas:** Fokus pada **Daftar Pasien Aktif**, form **Kirim Notifikasi**, dan **Riwayat Pengiriman**.

## Palet
- Utama: `#0077B6` Ocean Blue
- Latar: `#F0F8FF` Alice Blue
- Aksen: `#00B4D8` Cyan lembut

## Stack
HTML, CSS, JavaScript → Laravel Blade & PostgreSQL (5 tabel inti: `admins`, `patients`, `patient_accounts`, `notifications`, `notification_recipients`, lihat [ERD_v2.md](file:///Users/didarmuktafabillah/Documents/EXPOsmt3/PULIH/ERD_v2.md)).
