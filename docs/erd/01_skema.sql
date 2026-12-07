-- ============================================================
-- 01_skema.sql — Skema Basis Data PULIH v2.0 (Fokus Notifikasi)
-- Proyek Kelompok PABW (Tim affh iyh)
-- Compatible dengan MySQL 8+ (XAMPP/MAMP/Laragon)
-- ============================================================

DROP DATABASE IF EXISTS pulih_v2;
CREATE DATABASE pulih_v2
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE pulih_v2;

-- 1. Tabel ADMIN (pengirim notifikasi)
CREATE TABLE admins (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nama VARCHAR(120) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    kata_sandi VARCHAR(255) NOT NULL,
    dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    diperbarui_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 2. Tabel PASIEN (profil penerima notifikasi)
CREATE TABLE patients (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nama_lengkap VARCHAR(150) NOT NULL,
    tanggal_lahir DATE NOT NULL,
    kontak VARCHAR(100) NOT NULL,
    dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    diperbarui_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 3. Tabel AKUN_PASIEN (relasi 1:1 dengan patients, hasil daftar & aktivasi)
CREATE TABLE patient_accounts (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_pasien BIGINT UNSIGNED NOT NULL UNIQUE,
    username VARCHAR(100) NOT NULL UNIQUE,
    kata_sandi VARCHAR(255) NOT NULL,
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    diaktivasi_pada TIMESTAMP NULL DEFAULT NULL,
    dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_patient_accounts_pasien
        FOREIGN KEY (id_pasien) REFERENCES patients(id)
        ON DELETE CASCADE
);

-- 4. Tabel NOTIFIKASI (relasi 1:N dari admins)
CREATE TABLE notifications (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_admin BIGINT UNSIGNED NOT NULL,
    judul VARCHAR(180) NOT NULL,
    pesan TEXT NOT NULL,
    kanal ENUM('web', 'telegram') NOT NULL DEFAULT 'web',
    dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notifications_admin
        FOREIGN KEY (id_admin) REFERENCES admins(id)
        ON DELETE RESTRICT
);

-- 5. Tabel Jembatan PENERIMA_NOTIFIKASI (memecah relasi M:N antara notifications dan patients)
CREATE TABLE notification_recipients (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_notifikasi BIGINT UNSIGNED NOT NULL,
    id_pasien BIGINT UNSIGNED NOT NULL,
    status_kirim ENUM('queued', 'sent', 'failed') NOT NULL DEFAULT 'queued',
    dikirim_pada TIMESTAMP NULL DEFAULT NULL,
    dibaca_pada TIMESTAMP NULL DEFAULT NULL,
    dibuat_pada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_notif_pasien (id_notifikasi, id_pasien),
    CONSTRAINT fk_recipients_notifikasi
        FOREIGN KEY (id_notifikasi) REFERENCES notifications(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_recipients_pasien
        FOREIGN KEY (id_pasien) REFERENCES patients(id)
        ON DELETE CASCADE
);
