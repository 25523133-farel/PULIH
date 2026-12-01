# Entity Relationship Diagram (ERD) — PULIH

Dokumen ini merepresentasikan skema basis data proyek **PULIH (Sistem Manajemen Kontrol Pasien PTM)** dalam Bahasa Indonesia, disusun berdasarkan migrasi Laravel ([2026_11_25_000001_create_pulih_tables.php](file:///Users/didarmuktafabillah/Documents/EXPOsmt3/PULIH/database/migrations/2026_11_25_000001_create_pulih_tables.php)) dan skema Supabase PostgreSQL ([20261125000000_pulih_schema.sql](file:///Users/didarmuktafabillah/Documents/EXPOsmt3/PULIH/supabase/migrations/20261125000000_pulih_schema.sql)).

## Diagram ERD (Mermaid)

```mermaid
erDiagram
    PENGGUNA {
        bigint id PK
        varchar nama
        varchar email UK
        varchar peran "patient | admin | doctor"
        varchar status "pending | active | referred | inactive"
        varchar kata_sandi
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    DOKTER {
        bigint id PK
        bigint id_pengguna FK "opsional"
        varchar kode UK
        varchar nama
        varchar spesialisasi
        varchar poliklinik
        boolean aktif
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    PASIEN {
        bigint id PK
        varchar kode UK
        bigint id_pengguna FK "opsional"
        bigint id_dokter FK "opsional"
        varchar nama_lengkap
        date tanggal_lahir
        varchar nomor_rm UK
        varchar nik "opsional"
        varchar kode_pembeda_opsional "opsional"
        varchar kontak
        varchar jenis_kepesertaan "BPJS | Non-BPJS"
        varchar keputusan_dokter "kontrol | rujuk | selesai"
        varchar status_akun "pending | active | referred | inactive"
        date rekomendasi_tanggal "opsional"
        varchar nomor_rujukan "opsional"
        date pengingat_dikirim_pada "opsional"
        varchar pengingat_oleh "opsional"
        integer jumlah_pengingat
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    PEMERIKSAAN {
        bigint id PK
        bigint id_pasien FK
        bigint id_dokter FK "opsional"
        date tanggal_periksa
        varchar poli
        varchar nomor_antrean
        varchar status_kehadiran
        varchar tekanan_darah
        varchar gula_darah
        varchar kolesterol
        varchar berat_tinggi
        varchar status_klinis
        text catatan_dokter "opsional"
        boolean pemeriksaan_terbaru
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    KEPUTUSAN_KLINIS {
        bigint id PK
        bigint id_pemeriksaan FK
        bigint id_pasien FK
        bigint id_dokter FK "opsional"
        varchar tindak_lanjut "kontrol | rujuk | selesai"
        date rekomendasi_tanggal "opsional"
        text alasan "opsional"
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    JADWAL_KONTROL {
        bigint id PK
        bigint id_pasien FK
        bigint id_dokter FK "opsional"
        date rekomendasi_tanggal
        varchar status "needs_reminder | reminded | booked | completed | cancelled"
        text catatan "opsional"
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    SLOT_JADWAL {
        bigint id PK
        varchar kode UK
        bigint id_dokter FK "opsional"
        varchar sesi "Pagi | Siang"
        varchar jam_mulai
        varchar jam_selesai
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
        bigint id_slot FK
        bigint id_jadwal_kontrol FK "opsional"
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
        timestamptz diperbarui_pada
    }

    KEHADIRAN {
        bigint id PK
        bigint id_booking FK, UK
        varchar status "pending | present | absent"
        varchar diverifikasi_oleh "opsional"
        varchar label_waktu_verifikasi "opsional"
        timestamptz diverifikasi_pada "opsional"
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    NOTIFIKASI {
        bigint id PK
        bigint id_pasien FK
        bigint id_jadwal_kontrol FK "opsional"
        bigint id_booking FK "opsional"
        varchar jenis "pengingat_daftar | pengingat_h3"
        varchar dikirim_oleh_admin
        varchar kanal
        varchar status "queued | sent | failed"
        text pesan "opsional"
        timestamptz dikirim_pada
        varchar referensi_penyedia "opsional"
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    RUJUKAN {
        bigint id PK
        bigint id_pasien FK
        bigint id_pemeriksaan FK "opsional"
        bigint id_dokter FK "opsional"
        varchar nomor_surat UK
        varchar faskes_tujuan
        varchar status "draft | issued | cancelled"
        text alasan_medis "opsional"
        timestamptz diterbitkan_pada
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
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

    PENGGUNA ||--o{ DOKTER : "memiliki akun"
    PENGGUNA ||--o{ PASIEN : "memiliki akun"

    DOKTER ||--o{ PASIEN : "menangani"
    DOKTER ||--o{ PEMERIKSAAN : "melakukan"
    DOKTER ||--o{ KEPUTUSAN_KLINIS : "membuat"
    DOKTER ||--o{ JADWAL_KONTROL : "menginstruksikan"
    DOKTER ||--o{ SLOT_JADWAL : "memiliki"
    DOKTER ||--o{ RUJUKAN : "menerbitkan"

    PASIEN ||--o{ PEMERIKSAAN : "menjalani"
    PASIEN ||--o{ KEPUTUSAN_KLINIS : "menerima"
    PASIEN ||--o{ JADWAL_KONTROL : "dijadwalkan"
    PASIEN ||--o{ PEMESANAN_KONTROL : "membuat"
    PASIEN ||--o{ NOTIFIKASI : "menerima"
    PASIEN ||--o{ RUJUKAN : "dirujuk melalui"

    PEMERIKSAAN ||--o{ KEPUTUSAN_KLINIS : "menghasilkan"
    PEMERIKSAAN ||--o{ RUJUKAN : "memicu"

    JADWAL_KONTROL ||--o{ PEMESANAN_KONTROL : "dipenuhi oleh"
    JADWAL_KONTROL ||--o{ NOTIFIKASI : "diingatkan melalui"

    SLOT_JADWAL ||--o{ PEMESANAN_KONTROL : "dialokasikan ke"

    PEMESANAN_KONTROL ||--|| NOMOR_ANTREAN : "menghasilkan"
    PEMESANAN_KONTROL ||--|| KEHADIRAN : "diverifikasi oleh"
    PEMESANAN_KONTROL ||--o{ NOTIFIKASI : "dinotifikasi via"
```

---

## Ringkasan Entitas (13 Tabel)

| No | Entitas (Bahasa Indonesia) | Nama Tabel di Database | Fungsi Utama | Relasi Kunci |
| :- | :--- | :--- | :--- | :--- |
| 1 | `PENGGUNA` | `users` | Akun autentikasi aktor sistem (`patient`, `admin`, `doctor`). | 1:N ke `DOKTER`, `PASIEN` |
| 2 | `DOKTER` | `doctors` | Master data dokter pemeriksa di Poli PTM. | N:1 ke `PENGGUNA`; 1:N ke `PASIEN`, `PEMERIKSAAN`, `KEPUTUSAN_KLINIS`, `JADWAL_KONTROL`, `SLOT_JADWAL`, `RUJUKAN` |
| 3 | `PASIEN` | `patients` | Data pasien tervalidasi, kategori kepesertaan (`BPJS` / `Non-BPJS`), dan status akun kontrol. | N:1 ke `PENGGUNA`, `DOKTER`; 1:N ke `PEMERIKSAAN`, `KEPUTUSAN_KLINIS`, `JADWAL_KONTROL`, `PEMESANAN_KONTROL`, `NOTIFIKASI`, `RUJUKAN` |
| 4 | `PEMERIKSAAN` | `examinations` | Catatan hasil pemeriksaan fisik & tanda vital PTM (tekanan darah, gula darah, kolesterol). | N:1 ke `PASIEN`, `DOKTER`; 1:N ke `KEPUTUSAN_KLINIS`, `RUJUKAN` |
| 5 | `KEPUTUSAN_KLINIS` | `clinical_decisions` | Keputusan tindak lanjut medis oleh dokter (`kontrol`, `rujuk`, atau `selesai`). | N:1 ke `PEMERIKSAAN`, `PASIEN`, `DOKTER` |
| 6 | `JADWAL_KONTROL` | `control_schedules` | Instruksi jadwal kontrol berikutnya dari dokter untuk dipantau dan diingatkan admin. | N:1 ke `PASIEN`, `DOKTER`; 1:N ke `PEMESANAN_KONTROL`, `NOTIFIKASI` |
| 7 | `SLOT_JADWAL` | `appointment_slots` | Master slot jam praktik dokter (`Pagi` / `Siang`) beserta kapasitas kuota per slot. | N:1 ke `DOKTER`; 1:N ke `PEMESANAN_KONTROL` |
| 8 | `PEMESANAN_KONTROL` | `bookings` | Data pemesanan jadwal kontrol daring pasien pada tanggal dan slot tertentu. | N:1 ke `PASIEN`, `SLOT_JADWAL`, `JADWAL_KONTROL`; 1:1 ke `NOMOR_ANTREAN`, `KEHADIRAN`; 1:N ke `NOTIFIKASI` |
| 9 | `NOMOR_ANTREAN` | `queue_numbers` | Nomor antrean dan estimasi waktu kedatangan yang terbit otomatis untuk setiap pemesanan. | 1:1 ke `PEMESANAN_KONTROL` (`id_booking` unik) |
| 10 | `KEHADIRAN` | `attendances` | Catatan verifikasi kehadiran fisik pasien oleh petugas admin saat hari kontrol. | 1:1 ke `PEMESANAN_KONTROL` (`id_booking` unik) |
| 11 | `NOTIFIKASI` | `notifications` | Log pengiriman pengingat dua tahap (`pengingat_daftar` dan `pengingat_h3`) via WhatsApp. | N:1 ke `PASIEN`, `JADWAL_KONTROL`, `PEMESANAN_KONTROL` |
| 12 | `RUJUKAN` | `referrals` | Surat rujukan BPJS untuk pasien dengan keputusan medis `rujuk`. | N:1 ke `PASIEN`, `PEMERIKSAAN`, `DOKTER` |
| 13 | `LOG_AUDIT` | `audit_logs` | Jejak audit aktivitas kritis sistem (tidak memiliki foreign key fisik; mereferensikan entitas melalui kolom `entitas` dan `id_entitas`). | Referensi logis ke berbagai entitas |
