# Entity Relationship Diagram (ERD) — PULIH

Dokumen ini merepresentasikan skema basis data proyek **PULIH (Sistem Manajemen Kontrol Pasien PTM)** dalam Bahasa Indonesia (tanpa entitas dokter/pemeriksaan klinis).

## Diagram ERD (Mermaid)

```mermaid
erDiagram
    PENGGUNA {
        bigint id PK
        varchar nama
        varchar email UK
        varchar peran "patient | admin"
        varchar status " active | inactive"
        varchar kata_sandi
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    PASIEN {
        bigint id PK
        varchar kode UK
        bigint id_pengguna FK "opsional"
        varchar nama_lengkap
        date tanggal_lahir
        varchar nomor_rm UK
        varchar nik "opsional"
        varchar kontak
        varchar status_akun "active | inactive"
        date rekomendasi_tanggal "opsional"
        date pengingat_dikirim_pada "opsional"
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    JADWAL_KONTROL {
        bigint id PK
        bigint id_pasien FK
        date rekomendasi_tanggal
        varchar status "reminded | booked | completed | cancelled"
        text catatan "opsional"
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    SLOT_JADWAL {
        bigint id PK
        varchar kode UK
        varchar sesi "Pagi | Siang | Sore"
        varchar jam_mulai
        integer menit_mulai
        integer kapasitas
        boolean aktif
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    PEMESANAN_KONTROL {
        bigint id PK
        varchar kode UK
        bigint id_pasien FK
        bigint id_slot FK "opsional"
        bigint id_jadwal_kontrol FK
        date tanggal_kontrol
        varchar nomor_antrean
        integer urutan_dalam_slot
        varchar status "confirmed | cancelled | completed | no_show"
        timestamptz waktu_booking
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    NOMOR_ANTREAN {
        bigint id PK
        bigint id_booking FK, UK
        date tanggal
        varchar nomor
        integer urutan_slot
        varchar estimasi_datang "opsional"
        varchar cakupan_antrean
        timestamptz dibuat_pada
    }

    KEHADIRAN {
        bigint id PK
        bigint id_booking FK, UK
        varchar status "absent |  present"
        varchar diverifikasi_oleh
        timestamptz diverifikasi_pada "opsional"
    }

    NOTIFIKASI {
        bigint id PK
        bigint id_pasien FK
        bigint id_jadwal_kontrol FK
        bigint id_booking FK
        varchar jenis "pengingat_daftar | pengingat_h3"
        varchar dikirim_oleh_admin
        varchar kanal
        varchar status "queued | sent | failed"
        text pesan
        timestamptz dikirim_pada
    }

    LOG_AUDIT {
        bigint id PK
        varchar peran_aktor
        varchar nama_aktor
        varchar aksi
        varchar entitas
        varchar id_entitas "opsional"
        jsonb detail "opsional"
        timestamptz terjadi_pada
    }

    PENGGUNA ||--o{ PASIEN : "memiliki akun"

    PASIEN ||--o{ JADWAL_KONTROL : "dijadwalkan"
    PASIEN ||--o{ PEMESANAN_KONTROL : "membuat"
    PASIEN ||--o{ NOTIFIKASI : "menerima"

    JADWAL_KONTROL ||--o{ PEMESANAN_KONTROL : "dipenuhi oleh"
    JADWAL_KONTROL ||--o{ NOTIFIKASI : "diingatkan melalui"

    SLOT_JADWAL ||--o{ PEMESANAN_KONTROL : "dialokasikan ke"

    PEMESANAN_KONTROL ||--|| NOMOR_ANTREAN : "menghasilkan"
    PEMESANAN_KONTROL ||--|| KEHADIRAN : "diverifikasi oleh"
    PEMESANAN_KONTROL ||--o{ NOTIFIKASI : "dinotifikasi via"
```

---

## Ringkasan Entitas (9 Tabel)

| No  | Entitas (Bahasa Indonesia) | Nama Tabel di Database | Fungsi Utama                                                                                           | Relasi Kunci                                                                                               |
| :-- | :------------------------- | :--------------------- | :----------------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------- |
| 1   | `PENGGUNA`                 | `users`                | Akun autentikasi aktor sistem (`patient`, `admin`).                                                    | 1:N ke `PASIEN`                                                                                            |
| 2   | `PASIEN`                   | `patients`             | Data pasien tervalidasi, dan status akun kontrol.                                                      | N:1 ke `PENGGUNA`; 1:N ke `JADWAL_KONTROL`, `PEMESANAN_KONTROL`, `NOTIFIKASI`                              |
| 3   | `JADWAL_KONTROL`           | `control_schedules`    | Jadwal kontrol berikutnya untuk dipantau dan diingatkan admin.                                         | N:1 ke `PASIEN`; 1:N ke `PEMESANAN_KONTROL`, `NOTIFIKASI`                                                  |
| 4   | `SLOT_JADWAL`              | `appointment_slots`    | Master slot jam praktik (`Pagi` / `Siang` / 'Sore') beserta kapasitas kuota per slot.                  | 1:N ke `PEMESANAN_KONTROL`                                                                                 |
| 5   | `PEMESANAN_KONTROL`        | `bookings`             | Data pemesanan jadwal kontrol daring pasien pada tanggal dan slot tertentu.                            | N:1 ke `PASIEN`, `SLOT_JADWAL`, `JADWAL_KONTROL`; 1:1 ke `NOMOR_ANTREAN`, `KEHADIRAN`; 1:N ke `NOTIFIKASI` |
| 6   | `NOMOR_ANTREAN`            | `queue_numbers`        | Nomor antrean dan estimasi waktu kedatangan yang terbit otomatis untuk setiap pemesanan.               | 1:1 ke `PEMESANAN_KONTROL` (`id_booking` unik)                                                             |
| 7   | `KEHADIRAN`                | `attendances`          | Catatan verifikasi kehadiran fisik pasien oleh petugas admin saat hari kontrol.                        | 1:1 ke `PEMESANAN_KONTROL` (`id_booking` unik)                                                             |
| 8   | `NOTIFIKASI`               | `notifications`        | Log pengiriman pengingat dua tahap (`pengingat_daftar` dan `pengingat_h3`) via Telegram.               | N:1 ke `PASIEN`, `JADWAL_KONTROL`, `PEMESANAN_KONTROL`                                                     |
| 9   | `LOG_AUDIT`                | `audit_logs`           | Jejak audit aktivitas kritis sistem (mereferensikan entitas melalui kolom `entitas` dan `id_entitas`). | Referensi logis ke berbagai entitas                                                                        |
