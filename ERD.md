# Entity Relationship Diagram (ERD) — PULIH

Dokumen ini merepresentasikan skema basis data proyek **PULIH (Sistem Manajemen Kontrol Pasien PTM)** berdasarkan migrasi Laravel ([2026_11_25_000001_create_pulih_tables.php](file:///Users/didarmuktafabillah/Documents/EXPOsmt3/PULIH/database/migrations/2026_11_25_000001_create_pulih_tables.php)) dan skema Supabase PostgreSQL ([20261125000000_pulih_schema.sql](file:///Users/didarmuktafabillah/Documents/EXPOsmt3/PULIH/supabase/migrations/20261125000000_pulih_schema.sql)).

## Diagram ERD (Mermaid)

```mermaid
erDiagram
    users {
        bigint id PK
        varchar name
        varchar email UK
        varchar role "patient | admin | doctor"
        varchar status "pending | active | referred | inactive"
        varchar password
        timestamptz created_at
        timestamptz updated_at
    }

    doctors {
        bigint id PK
        bigint user_id FK "nullable"
        varchar code UK
        varchar name
        varchar specialization
        varchar polyclinic
        boolean is_active
        timestamptz created_at
        timestamptz updated_at
    }

    patients {
        bigint id PK
        varchar code UK
        bigint user_id FK "nullable"
        bigint doctor_id FK "nullable"
        varchar nama_lengkap
        date tanggal_lahir
        varchar nomor_rm UK
        varchar nik "nullable"
        varchar kode_pembeda_opsional "nullable"
        varchar kontak
        varchar jenis_kepesertaan "BPJS | Non-BPJS"
        varchar keputusan_dokter "kontrol | rujuk | selesai"
        varchar status_akun "pending | active | referred | inactive"
        date rekomendasi_tanggal "nullable"
        varchar nomor_rujukan "nullable"
        date reminder_sent_at "nullable"
        varchar reminder_by "nullable"
        integer reminder_count
        timestamptz created_at
        timestamptz updated_at
    }

    examinations {
        bigint id PK
        bigint patient_id FK
        bigint doctor_id FK "nullable"
        date tanggal_periksa
        varchar poli
        varchar nomor_antrean
        varchar status_kehadiran
        varchar tekanan_darah
        varchar gula_darah
        varchar kolesterol
        varchar berat_tinggi
        varchar status_klinis
        text catatan_dokter "nullable"
        boolean is_latest
        timestamptz created_at
        timestamptz updated_at
    }

    clinical_decisions {
        bigint id PK
        bigint examination_id FK
        bigint patient_id FK
        bigint doctor_id FK "nullable"
        varchar tindak_lanjut "kontrol | rujuk | selesai"
        date rekomendasi_tanggal "nullable"
        text alasan "nullable"
        timestamptz created_at
        timestamptz updated_at
    }

    control_schedules {
        bigint id PK
        bigint patient_id FK
        bigint doctor_id FK "nullable"
        date rekomendasi_tanggal
        varchar status "needs_reminder | reminded | booked | completed | cancelled"
        text catatan "nullable"
        timestamptz created_at
        timestamptz updated_at
    }

    appointment_slots {
        bigint id PK
        varchar code UK
        bigint doctor_id FK "nullable"
        varchar sesi "Pagi | Siang"
        varchar jam_mulai
        varchar jam_selesai
        integer start_minute
        integer kapasitas
        boolean is_active
        timestamptz created_at
        timestamptz updated_at
    }

    bookings {
        bigint id PK
        varchar code UK
        bigint patient_id FK
        bigint slot_id FK
        bigint control_schedule_id FK "nullable"
        date tanggal_kontrol
        varchar nomor_antrean
        integer urutan_dalam_slot
        varchar status "confirmed | cancelled | completed | no_show"
        timestamptz waktu_booking
        timestamptz created_at
        timestamptz updated_at
    }

    queue_numbers {
        bigint id PK
        bigint booking_id FK, UK
        date tanggal
        varchar nomor
        integer urutan_slot
        varchar estimasi_datang "nullable"
        varchar cakupan_antrean
        timestamptz created_at
        timestamptz updated_at
    }

    attendances {
        bigint id PK
        bigint booking_id FK, UK
        varchar status "pending | present | absent"
        varchar verified_by "nullable"
        varchar verified_at_label "nullable"
        timestamptz verified_at "nullable"
        timestamptz created_at
        timestamptz updated_at
    }

    notifications {
        bigint id PK
        bigint patient_id FK
        bigint control_schedule_id FK "nullable"
        bigint booking_id FK "nullable"
        varchar jenis "pengingat_daftar | pengingat_h3"
        varchar sent_by_admin
        varchar kanal
        varchar status "queued | sent | failed"
        text pesan "nullable"
        timestamptz sent_at
        varchar provider_reference "nullable"
        timestamptz created_at
        timestamptz updated_at
    }

    referrals {
        bigint id PK
        bigint patient_id FK
        bigint examination_id FK "nullable"
        bigint doctor_id FK "nullable"
        varchar nomor_surat UK
        varchar faskes_tujuan
        varchar status "draft | issued | cancelled"
        text alasan_medis "nullable"
        timestamptz issued_at
        timestamptz created_at
        timestamptz updated_at
    }

    audit_logs {
        bigint id PK
        varchar actor_role
        varchar actor_name
        varchar action
        varchar entity
        varchar entity_id "nullable"
        jsonb details "nullable"
        timestamptz occurred_at
    }

    users ||--o{ doctors : "has account"
    users ||--o{ patients : "has account"

    doctors ||--o{ patients : "manages"
    doctors ||--o{ examinations : "performs"
    doctors ||--o{ clinical_decisions : "makes"
    doctors ||--o{ control_schedules : "instructs"
    doctors ||--o{ appointment_slots : "owns"
    doctors ||--o{ referrals : "issues"

    patients ||--o{ examinations : "undergoes"
    patients ||--o{ clinical_decisions : "receives"
    patients ||--o{ control_schedules : "scheduled for"
    patients ||--o{ bookings : "creates"
    patients ||--o{ notifications : "receives"
    patients ||--o{ referrals : "referred via"

    examinations ||--o{ clinical_decisions : "produces"
    examinations ||--o{ referrals : "triggers"

    control_schedules ||--o{ bookings : "fulfilled by"
    control_schedules ||--o{ notifications : "reminds"

    appointment_slots ||--o{ bookings : "allocated to"

    bookings ||--|| queue_numbers : "generates"
    bookings ||--|| attendances : "verified by"
    bookings ||--o{ notifications : "notified via"
```

---

## Ringkasan Entitas (13 Tabel)

| No | Tabel | Fungsi Utama | Relasi Kunci |
| :- | :--- | :--- | :--- |
| 1 | `users` | Akun autentikasi aktor sistem (`patient`, `admin`, `doctor`). | 1:N ke `doctors`, `patients` |
| 2 | `doctors` | Master data dokter pemeriksa di Poli PTM. | N:1 ke `users`; 1:N ke `patients`, `examinations`, `clinical_decisions`, `control_schedules`, `appointment_slots`, `referrals` |
| 3 | `patients` | Data pasien tervalidasi, kategori kepesertaan (`BPJS` / `Non-BPJS`), dan status akun kontrol. | N:1 ke `users`, `doctors`; 1:N ke `examinations`, `clinical_decisions`, `control_schedules`, `bookings`, `notifications`, `referrals` |
| 4 | `examinations` | Catatan hasil pemeriksaan fisik & tanda vital PTM (tekanan darah, gula darah, kolesterol). | N:1 ke `patients`, `doctors`; 1:N ke `clinical_decisions`, `referrals` |
| 5 | `clinical_decisions` | Keputusan tindak lanjut medis oleh dokter (`kontrol`, `rujuk`, atau `selesai`). | N:1 ke `examinations`, `patients`, `doctors` |
| 6 | `control_schedules` | Instruksi jadwal kontrol berikutnya dari dokter untuk dipantau dan diingatkan admin. | N:1 ke `patients`, `doctors`; 1:N ke `bookings`, `notifications` |
| 7 | `appointment_slots` | Master slot jam praktik dokter (`Pagi` / `Siang`) beserta kapasitas kuota per slot. | N:1 ke `doctors`; 1:N ke `bookings` |
| 8 | `bookings` | Data pemesanan jadwal kontrol daring pasien pada tanggal dan slot tertentu. | N:1 ke `patients`, `appointment_slots`, `control_schedules`; 1:1 ke `queue_numbers`, `attendances`; 1:N ke `notifications` |
| 9 | `queue_numbers` | Nomor antrean dan estimasi waktu kedatangan yang terbit otomatis untuk setiap booking. | 1:1 ke `bookings` (`booking_id` unik) |
| 10 | `attendances` | Catatan verifikasi kehadiran fisik pasien oleh petugas admin saat hari kontrol. | 1:1 ke `bookings` (`booking_id` unik) |
| 11 | `notifications` | Log pengiriman pengingat dua tahap (`pengingat_daftar` dan `pengingat_h3`) via WhatsApp. | N:1 ke `patients`, `control_schedules`, `bookings` |
| 12 | `referrals` | Surat rujukan BPJS untuk pasien dengan keputusan medis `rujuk`. | N:1 ke `patients`, `examinations`, `doctors` |
| 13 | `audit_logs` | Jejak audit aktivitas kritis sistem (tidak memiliki foreign key fisik; mereferensikan entitas melalui kolom `entity` dan `entity_id`). | Referensi logis ke berbagai entitas |
