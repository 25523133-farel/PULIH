# Entity Relationship Diagram (ERD) — PULIH v2.0 (Fokus Notifikasi)

Dokumen ini merepresentasikan skema basis data **PULIH v2.0** yang diringkas untuk efisiensi pengerjaan Desember 2026 (alur: **Pasien daftar & aktivasi akun → Pasien login → Admin kirim notifikasi ke Pasien → Pasien menerima notifikasi**).

Entitas **`ADMIN`** dan **`PASIEN`** dipisahkan secara eksplisit agar peran masing-masing langsung terlihat jelas di diagram, sekaligus memenuhi seluruh jenis kardinalitas utama: **1:1 (One-to-One)**, **1:N (One-to-Many)**, **N:1 (Many-to-One)**, dan **M:N (Many-to-Many)** lengkap dengan **PK**, **FK**, dan **UK**.

> Referensi PRD: [PRD_PULIH_v2.0.md](file:///Users/didarmuktafabillah/Documents/EXPOsmt3/PULIH/PRD_PULIH_v2.0.md)

---

## 1. Diagram ERD Konseptual (Menampilkan 1:1, 1:N, N:1, dan M:N)

Diagram ini menampilkan relasi **Many-to-Many (`M:N`)** secara langsung antara `NOTIFIKASI` dan `PASIEN` (satu notifikasi dari Admin bisa dikirim ke banyak pasien sekaligus, dan satu pasien bisa menerima banyak notifikasi).

```mermaid
erDiagram
    ADMIN {
        bigint id PK
        varchar nama
        varchar email "UK"
        varchar kata_sandi
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    PASIEN {
        bigint id PK
        varchar nama_lengkap
        date tanggal_lahir
        varchar kontak "No HP atau Telegram Chat ID"
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    AKUN_PASIEN {
        bigint id PK
        bigint id_pasien FK "UK"
        varchar username "UK"
        varchar kata_sandi
        varchar status "active, inactive"
        timestamptz diaktivasi_pada
        timestamptz dibuat_pada
    }

    NOTIFIKASI {
        bigint id PK
        bigint id_admin FK "ref ADMIN.id"
        varchar judul
        text pesan
        varchar kanal "web, telegram"
        timestamptz dibuat_pada
    }

    PASIEN ||--|| AKUN_PASIEN : "1 to 1 memiliki akun aktivasi"
    ADMIN ||--o{ NOTIFIKASI : "1 to N mengirim notifikasi"
    NOTIFIKASI }o--o{ PASIEN : "M to N dikirim ke pasien"
```

---

## 2. Diagram ERD Fisik / Implementasi PostgreSQL (Resolusi M:N)

Pada implementasi basis data relasional (PostgreSQL / Laravel), relasi **Many-to-Many (`M:N`)** antara `NOTIFIKASI` dan `PASIEN` dipecah menggunakan tabel perantara (*junction/pivot table*) **`PENERIMA_NOTIFIKASI`** (`notification_recipients`).

```mermaid
erDiagram
    ADMIN {
        bigint id PK
        varchar nama
        varchar email "UK"
        varchar kata_sandi
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    PASIEN {
        bigint id PK
        varchar nama_lengkap
        date tanggal_lahir
        varchar kontak "No HP atau Telegram Chat ID"
        timestamptz dibuat_pada
        timestamptz diperbarui_pada
    }

    AKUN_PASIEN {
        bigint id PK
        bigint id_pasien FK "UK"
        varchar username "UK"
        varchar kata_sandi
        varchar status "active, inactive"
        timestamptz diaktivasi_pada
        timestamptz dibuat_pada
    }

    NOTIFIKASI {
        bigint id PK
        bigint id_admin FK "ref ADMIN.id"
        varchar judul
        text pesan
        varchar kanal "web, telegram"
        timestamptz dibuat_pada
    }

    PENERIMA_NOTIFIKASI {
        bigint id PK
        bigint id_notifikasi FK "ref NOTIFIKASI.id"
        bigint id_pasien FK "ref PASIEN.id"
        varchar status_kirim "queued, sent, failed"
        timestamptz dikirim_pada "opsional"
        timestamptz dibaca_pada "opsional"
        timestamptz dibuat_pada
    }

    PASIEN ||--|| AKUN_PASIEN : "1 to 1 memiliki akun aktivasi"
    ADMIN ||--o{ NOTIFIKASI : "1 to N mengirim"
    NOTIFIKASI ||--o{ PENERIMA_NOTIFIKASI : "1 to N ditujukan ke"
    PASIEN ||--o{ PENERIMA_NOTIFIKASI : "1 to N menerima"
```

> **Catatan Composite Unique Key:** Pada tabel `PENERIMA_NOTIFIKASI`, kombinasi `(id_notifikasi, id_pasien)` diberi constraint **UNIQUE** agar satu notifikasi yang sama tidak terkirim ganda ke pasien yang sama.

---

## 3. Ringkasan Kardinalitas Relasi (1:1, 1:N, N:1, M:N)

| Jenis Relasi | Entitas Asal → Tujuan | Penjelasan Bisnis | Implementasi Kunci |
| :--- | :--- | :--- | :--- |
| **One-to-One (`1:1`)** | `PASIEN` ↔ `AKUN_PASIEN` | Satu pasien hasil pendaftaran memiliki tepat satu akun aktivasi untuk login (dan sebaliknya). | `AKUN_PASIEN.id_pasien` sebagai **FK** sekaligus **UK** merujuk ke `PASIEN.id` (**PK**). |
| **One-to-Many (`1:N`)** | `ADMIN` → `NOTIFIKASI` | Satu Admin dapat membuat dan mengirim **banyak** notifikasi. | `NOTIFIKASI.id_admin` sebagai **FK** merujuk ke `ADMIN.id` (**PK**). |
| **Many-to-One (`N:1`)** | `NOTIFIKASI` → `ADMIN` | **Banyak** notifikasi dikirim oleh **satu** Admin pengirim. *(Juga berlaku pada `PENERIMA_NOTIFIKASI` → `NOTIFIKASI` dan `PENERIMA_NOTIFIKASI` → `PASIEN`.)* | `NOTIFIKASI.id_admin` (**FK**) → `ADMIN.id` (**PK**). |
| **Many-to-Many (`M:N`)** | `NOTIFIKASI` ↔ `PASIEN` | **Satu** notifikasi dari Admin dapat dikirim ke **banyak** pasien sekaligus, dan **satu** pasien dapat menerima **banyak** notifikasi. | Dipecah melalui tabel perantara `PENERIMA_NOTIFIKASI` dengan **FK** `id_notifikasi` → `NOTIFIKASI.id` dan **FK** `id_pasien` → `PASIEN.id`. |

---

## 4. Ringkasan Entitas & Kunci (PK, FK, UK)

| No | Entitas | Nama Tabel | Primary Key (PK) | Foreign Key (FK) | Unique Key (UK) | Fungsi Utama |
| :-: | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `ADMIN` | `admins` | `id` | — | `email` | Akun login petugas Admin yang mengirim notifikasi ke pasien. |
| 2 | `PASIEN` | `patients` | `id` | — | — | Data profil pasien penerima notifikasi (nama, tanggal lahir, kontak). |
| 3 | `AKUN_PASIEN` | `patient_accounts` | `id` | `id_pasien` → `patients.id` | `id_pasien`, `username` | Akun aktivasi pasien (hasil daftar langsung aktif) yang dipakai untuk login. |
| 4 | `NOTIFIKASI` | `notifications` | `id` | `id_admin` → `admins.id` | — | Master pesan notifikasi (judul, isi, kanal) yang dibuat & dikirim oleh Admin. |
| 5 | `PENERIMA_NOTIFIKASI` | `notification_recipients` | `id` | `id_notifikasi` → `notifications.id`<br>`id_pasien` → `patients.id` | `(id_notifikasi, id_pasien)` | Tabel pivot pemecah **M:N** yang mencatat status kirim (`sent`/`failed`) dan waktu baca tiap pasien. |

---

## 5. Perubahan dari ERD v1 (`ERD.md`)

Tabel yang **dihapus** pada v2.0 karena fiturnya ditiadakan demi efisiensi pengerjaan Desember 2026:
- `JADWAL_KONTROL` (`control_schedules`)
- `SLOT_JADWAL` (`appointment_slots`)
- `PEMESANAN_KONTROL` (`bookings`)
- `NOMOR_ANTREAN` (`queue_numbers`)
- `KEHADIRAN` (`attendances`)
- `LOG_AUDIT` (`audit_logs`)
