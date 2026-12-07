# Product Requirements Document (PRD)

# PULIH (v2.0 — Revisi Ringkas Fokus Notifikasi)

**Aplikasi Pengiriman & Penerimaan Notifikasi Pengingat Pasien PTM**

| Informasi       | Detail                                                                                                           |
| --------------- | ---------------------------------------------------------------------------------------------------------------- |
| Nama aplikasi   | **PULIH**                                                                                                        |
| Jenis produk    | Aplikasi web pengiriman dan penerimaan notifikasi pengingat pasien PTM (MVP Ringkas)                             |
| Versi dokumen   | **2.0** (Revisi penyederhanaan fitur untuk efisiensi pengerjaan Desember 2026 — fokus penuh pada kirim & terima notifikasi) |
| Tanggal dokumen | 8 Desember 2026                                                                                                  |
| Status          | Revisi aktif untuk pengerjaan tugas Desember 2026                                                                |
| Tim             | Tim affh iyh                                                                                                     |
| Project Manager | Didar Muktafa Billah                                                                                             |
| Stack           | HTML, CSS, JavaScript, Laravel (PHP), PostgreSQL                                                                 |
| Dokumen sebelumnya | [PRD_PULIH_v1.2.md](file:///Users/didarmuktafabillah/Documents/EXPOsmt3/PULIH/PRD_PULIH_v1.2.md) (v1.4)       |

> **Catatan Revisi v2.0:** Demi efisiensi waktu pengerjaan tugas di bulan Desember 2026, seluruh fitur pendukung yang kompleks (**booking jadwal kontrol**, **lihat jadwal/slot dokter**, **nomor antrean**, **verifikasi kehadiran**, **riwayat kontrol & hasil pemeriksaan**, serta **surat rujukan BPJS**) **dihapus dari ruang lingkup**. PULIH v2.0 berfokus **100% pada alur: Pasien daftar & langsung aktivasi akun → Pasien login dari akun aktivasi → Admin mengirim notifikasi ke Pasien → Pasien menerima notifikasi**.

---

## 1. Ringkasan Produk

**PULIH v2.0** adalah aplikasi web sederhana yang berfungsi untuk **mengirimkan notifikasi pengingat** dari petugas/admin fasilitas kesehatan kepada pasien Penyakit Tidak Menular (PTM), khususnya pasien orang tua/lansia yang mudah lupa.

Alurnya dibuat sesederhana mungkin tanpa fitur tambahan yang memberatkan:
- **Pasien** melakukan **pendaftaran dan langsung aktivasi akun**, lalu **login** menggunakan akun hasil aktivasi tersebut untuk masuk ke halaman notifikasi.
- **Admin** melihat daftar pasien yang sudah aktif, lalu **mengirim pesan notifikasi pengingat** ke pasien serta memantau status pengirimannya.
- **Pasien** yang sudah login cukup **menerima dan membaca notifikasi** dari Admin dengan tampilan yang jelas, huruf besar, dan bahasa sehari-hari.

### 1.1 Masalah yang Diselesaikan

1. **Pasien pelupa melewatkan jadwal atau informasi penting:** Pasien (terutama lansia) sering lupa kapan harus datang atau melakukan tindak lanjut kesehatan karena tidak ada pengingat langsung.
2. **Pengiriman informasi manual oleh petugas tidak tercatat:** Petugas kesulitan mengirim dan melacak apakah pesan pengingat sudah benar-benar terkirim ke pasien.

### 1.2 Tujuan Produk

1. Menyediakan sistem pengiriman notifikasi yang cepat, ringan, dan mudah dioperasikan oleh Admin.
2. Memastikan Pasien dapat menerima dan membaca notifikasi pengingat tanpa alur yang rumit (tanpa booking, tanpa pilih slot, tanpa antrean).
3. Menjaga target penyelesaian pengembangan dan pengujian proyek agar tuntas tepat waktu pada **Desember 2026**.

### 1.3 Indikator Keberhasilan (KPI)

| ID     | KPI                          | Target | Cara ukur                                                                 |
| ------ | ---------------------------- | ------ | ------------------------------------------------------------------------- |
| KPI-01 | Notifikasi berhasil terkirim | ≥95%   | `notifikasi berstatus sent / total notifikasi yang dikirim × 100%`        |
| KPI-02 | Kemudahan kirim notifikasi   | ≤1 menit | Waktu Admin dari memilih pasien hingga notifikasi berstatus `sent`      |
| KPI-03 | Keterbacaan di sisi pasien   | 100% jelas | Pasien dapat langsung melihat pesan notifikasi terbaru tanpa navigasi rumit |

---

## 2. Pemangku Kepentingan

| Peran                   | Nama / pihak             | Tanggung jawab                                      |
| ----------------------- | ------------------------ | --------------------------------------------------- |
| Project Manager (PM)    | Didar Muktafa Billah     | Perencanaan, koordinasi, pengendalian ruang lingkup. |
| System Analyst (SA)     | Keysha Indira Satya Putri | Penyederhanaan kebutuhan, alur, dokumentasi.       |
| Backend Developer (BE)  | Farel Putra Ragil Wiyono | Laravel, API/logika pengiriman notifikasi, PostgreSQL. |
| Frontend Developer (FE) | Didar Muktafa Billah     | HTML, CSS, JavaScript, UI notifikasi ramah lansia.  |
| Quality Assurance (QA)  | Rizka Nabila Nuraini     | Skenario uji kirim & terima notifikasi.             |
| Pengguna akhir          | Admin & Pasien PTM       | Mengirim notifikasi (Admin) dan menerima notifikasi (Pasien). |

---

## 3. Ruang Lingkup

### 3.1 In Scope (Versi 2.0)

- **Pendaftaran & Aktivasi Akun Pasien:** Pasien mendaftar dan akun langsung dibuat/diaktivasi (`active`) agar siap digunakan untuk login.
- **Login Pasien (dari Akun Aktivasi):** Pasien login menggunakan akun yang sudah diaktivasi untuk langsung masuk ke halaman **Kotak Masuk Notifikasi**.
- **Login Admin:** Admin masuk ke panel pengelolaan untuk melihat daftar pasien aktif dan mengirim notifikasi.
- **Kirim Notifikasi oleh Admin ke Pasien:** Admin memilih pasien yang sudah aktif (satuan atau beberapa), mengisi judul/isi pesan pengingat, lalu mengirim notifikasi.
- **Penerimaan Notifikasi oleh Pasien:** Pasien menerima dan membaca notifikasi dari Admin pada halaman **Kotak Masuk Notifikasi** (UI ramah lansia) dan/atau kanal eksternal (mis. Telegram).
- **Riwayat & Status Pengiriman Notifikasi:** Admin melihat status pengiriman (`sent` / `failed`) beserta tombol **kirim ulang** jika gagal.

### 3.2 Out of Scope (Dihapus dari v2.0)

Seluruh fitur berikut **tidak dikerjakan** pada versi 2.0 demi efisiensi waktu Desember 2026:
- ❌ **Booking jadwal kontrol** dan pembatalan booking.
- ❌ **Lihat jadwal kontrol / jadwal praktik dokter** dan manajemen slot kapasitas.
- ❌ **Nomor antrean** dan estimasi jam kedatangan.
- ❌ **Verifikasi kehadiran pasien** (`present` / `absent` / `no_show`).
- ❌ **Riwayat kontrol & hasil pemeriksaan klinis** (tekanan darah, gula darah, kolesterol, dll.).
- ❌ **Peran Dokter**, keputusan medis (`kontrol` / `rujuk`), dan **surat rujukan BPJS**.
- ❌ Pemisahan jalur BPJS / non-BPJS.
- ❌ Pembayaran, telekonsultasi, laporan analitik kompleks, dan integrasi sistem faskes eksternal.

---

## 4. Peran dan Hak Akses

Hanya terdapat **2 peran** dalam sistem:

| Aktivitas                                | Pasien | Admin |
| ---------------------------------------- | :----: | :---: |
| Daftar & aktivasi akun pasien            |   ✓    |   —   |
| Login ke akun masing-masing              |   ✓    |   ✓   |
| Melihat daftar pasien aktif              |   —    |   ✓   |
| Menulis dan mengirim notifikasi ke pasien |   —    |   ✓   |
| Melihat status & riwayat pengiriman      |   —    |   ✓   |
| Mengirim ulang notifikasi yang gagal     |   —    |   ✓   |
| Menerima dan membaca notifikasi sendiri  |   ✓    |   —   |

---

## 5. Alur Bisnis End-to-End

Alur sistem dipangkas menjadi 4 langkah inti:

1. **Daftar & Aktivasi Akun Pasien:** Pasien mengisi form pendaftaran singkat (Nama Lengkap, Tanggal Lahir / Kontak, dan kredensial login), lalu sistem **langsung membuat dan mengaktifkan akun** pasien (`active`).
2. **Login Pasien:** Pasien masuk ke aplikasi menggunakan akun hasil aktivasi tersebut dan langsung diarahkan ke halaman **Kotak Masuk Notifikasi**.
3. **Kirim Notifikasi oleh Admin:** Admin login ke panel Admin, melihat daftar pasien yang sudah aktif, memilih penerima, menulis pesan pengingat, lalu menekan **Kirim Notifikasi**. Sistem menyimpan notifikasi ke PostgreSQL dan mencatat status `sent` atau `failed`.
4. **Terima Notifikasi:** Pasien yang sudah login langsung melihat dan membaca notifikasi dari Admin di halaman **Kotak Masuk Notifikasi** (dengan huruf besar ramah lansia) dan/atau menerimanya di kanal eksternal (Telegram).

```mermaid
flowchart LR
    P1[Pasien Daftar & Aktivasi Akun] --> P2[Pasien Login dari Akun Aktivasi]
    P2 --> P3[Halaman Kotak Masuk Notifikasi]
    A1[Admin Login] --> A2[Pilih Pasien Aktif & Kirim Notifikasi]
    A2 --> S[Sistem Simpan & Kirim: Sent / Failed]
    S --> P3
```

### 5.1 Status Entitas Minimum

| Entitas     | Status                     | Catatan                                                            |
| ----------- | -------------------------- | ------------------------------------------------------------------ |
| Akun Pasien | `active`, `inactive`       | Langsung `active` setelah pasien selesai daftar & aktivasi akun.   |
| Notifikasi  | `queued`, `sent`, `failed` | Mencatat status pengiriman notifikasi dari Admin ke Pasien.        |
| Baca        | `unread`, `read`           | Opsional: menandai apakah notifikasi di web sudah dibaca pasien.   |

---

## 6. Kebutuhan Fungsional (Functional Requirements)

### 6.1 Ringkasan Fitur Inti (v2.0)

| No | Fitur | Deskripsi | Aktor | Prioritas |
| :-: | :--- | :--- | :--- | :-: |
| 1 | **Daftar & Aktivasi Akun Pasien** | Pasien mendaftar dan langsung mendapatkan akun aktif yang siap digunakan untuk login. | Pasien | Must |
| 2 | **Login Pasien & Admin** | Pasien login memakai akun hasil aktivasi untuk melihat notifikasi; Admin login untuk mengelola pengiriman notifikasi. | Pasien, Admin | Must |
| 3 | **Kirim Notifikasi ke Pasien** | Admin melihat daftar pasien aktif, memilih penerima, menulis pesan pengingat, dan mengirim notifikasi. | Admin | Must |
| 4 | **Terima & Baca Notifikasi** | Pasien yang sudah login menerima dan membaca notifikasi dari Admin dengan tampilan ramah lansia (tanpa menu lain). | Pasien | Must |
| 5 | **Riwayat & Status Notifikasi** | Admin melihat daftar notifikasi yang sudah dikirim beserta status (`sent`/`failed`) dan opsi kirim ulang. | Admin | Must |

### 6.2 Daftar Kebutuhan Fungsional (FR)

| ID    | Modul / Fitur                    | Kebutuhan Sistem                                                                                                                    | Aktor         | Prioritas |
| ----- | -------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------- | ------------- | :-------: |
| FR-01 | **Daftar & Aktivasi Akun Pasien** | Pasien dapat mendaftar dengan mengisi data dasar (Nama Lengkap, Kontak/Email, Tanggal Lahir, dan Kata Sandi/PIN) lalu akun langsung aktif (`active`). | Pasien, Sistem | Must      |
| FR-02 | **Login Pasien (Akun Aktivasi)** | Pasien login menggunakan akun yang telah diaktivasi dan langsung diarahkan ke halaman **Kotak Masuk Notifikasi**.                   | Pasien        | Must      |
| FR-03 | **Login Admin & Daftar Pasien**  | Admin login ke panel Admin dan dapat melihat serta mencari daftar pasien yang sudah terdaftar/aktif sebagai target notifikasi.      | Admin         | Must      |
| FR-04 | **Kirim Notifikasi ke Pasien**   | Admin memilih satu atau beberapa pasien aktif, menuliskan judul & isi pesan (atau memilih template singkat), lalu mengirim notifikasi. | Admin         | Must      |
| FR-05 | **Pengiriman & Simpan Notifikasi** | Sistem menyimpan notifikasi ke database dan meneruskannya ke kotak masuk web pasien (serta kanal Telegram bila diaktifkan).         | Sistem        | Must      |
| FR-06 | **Terima Notifikasi Pasien**     | Pasien melihat daftar notifikasi yang dikirim Admin kepadanya pada halaman utama berhuruf besar, kontras tinggi, tanpa menu booking/kontrol. | Pasien        | Must      |
| FR-07 | **Status & Kirim Ulang**         | Admin melihat riwayat pengiriman beserta status (`sent` / `failed`), waktu kirim, dan tombol kirim ulang jika gagal.                | Admin         | Must      |
| FR-08 | **Tandai Sudah Dibaca**          | Pasien dapat menandai notifikasi di web sebagai sudah dibaca (`read`) agar pesan baru mudah dibedakan.                              | Pasien        | Should    |

### 6.3 Aturan Bisnis Kritis

- **BR-01:** Pasien hanya dapat login setelah proses pendaftaran & aktivasi akun selesai (`status = active`).
- **BR-02:** Hanya Admin terautentikasi yang dapat mengirim notifikasi ke pasien.
- **BR-03:** Pasien hanya dapat melihat notifikasi yang dikirimkan untuk dirinya sendiri, tidak dapat melihat notifikasi pasien lain.
- **BR-04:** Isi notifikasi wajib singkat, sopan, dan **tidak memuat data medis sensitif** (seperti diagnosis atau hasil lab).
- **BR-05:** Setiap pengiriman notifikasi wajib tercatat di tabel `notifications` lengkap dengan pengirim (Admin), penerima (Pasien), waktu kirim, dan statusnya.

---

## 7. User Stories dan Acceptance Criteria

### US-01 — Daftar & Aktivasi Akun Pasien (Pasien)
**Sebagai** Pasien, **saya ingin** mendaftar dan langsung mengaktifkan akun **agar** saya punya akun siap pakai untuk menerima notifikasi dari petugas.

**Acceptance criteria:**
- Pasien mengisi form pendaftaran singkat (Nama Lengkap, Kontak/Email, Tanggal Lahir, dan Kata Sandi/PIN).
- Sistem memvalidasi data tidak kosong dan mencegah duplikasi akun.
- Akun langsung berstatus `active` dan siap digunakan untuk login tanpa menunggu proses verifikasi berlapis.

### US-02 — Login Pasien dari Akun Aktivasi (Pasien)
**Sebagai** Pasien yang sudah mengaktifkan akun, **saya ingin** login menggunakan akun tersebut **agar** saya bisa langsung melihat notifikasi yang dikirim Admin.

**Acceptance criteria:**
- Pasien dapat login dengan kredensial akun hasil aktivasi.
- Setelah login berhasil, pasien langsung masuk ke halaman **Kotak Masuk Notifikasi** (tanpa landing page atau menu booking/kontrol).
- Jika kredensial salah atau akun tidak aktif, sistem menampilkan pesan kesalahan yang jelas.

### US-03 — Kirim Notifikasi ke Pasien (Admin)
**Sebagai** Admin, **saya ingin** memilih pasien yang sudah aktif dan mengirim notifikasi **agar** pasien segera mendapat pengingat tanpa proses booking yang rumit.

**Acceptance criteria:**
- Admin dapat melihat dan mencari daftar pasien yang sudah mendaftar & aktif.
- Admin dapat memilih satu atau lebih pasien, mengisi judul/isi pesan (tersedia template cepat), lalu menekan tombol **Kirim**.
- Sistem memvalidasi pesan tidak kosong, menyimpan serta mengirim notifikasi, dan menampilkan konfirmasi berhasil/gagal.

### US-04 — Terima & Baca Notifikasi (Pasien)
**Sebagai** Pasien (lansia), **saya ingin** menerima dan membaca notifikasi pengingat dari Admin dengan tampilan sederhana **agar** saya tidak bingung oleh banyak menu.

**Acceptance criteria:**
- Notifikasi yang dikirim Admin tampil di halaman **Kotak Masuk Notifikasi** pasien (dan/atau masuk ke Telegram bila diaktifkan).
- Tampilan web hanya berisi daftar notifikasi (tanpa tombol booking, jadwal, atau antrean), menggunakan huruf besar dan kontras tinggi.
- Notifikasi terbaru selalu tampil paling atas beserta waktu pengirimannya.

### US-05 — Pantau Status & Kirim Ulang (Admin)
**Sebagai** Admin, **saya ingin** melihat riwayat dan status notifikasi terkirim **agar** saya tahu pesan mana yang sukses dan mana yang perlu dikirim ulang.

**Acceptance criteria:**
- Halaman riwayat menampilkan nama penerima, ringkasan pesan, kanal, waktu kirim, dan badge status (`Terkirim` / `Gagal`).
- Jika berstatus `Gagal`, tersedia tombol **Kirim Ulang** yang memicu pengiriman ulang tanpa perlu mengetik ulang pesan.

---

## 8. Kebutuhan Nonfungsional (Ringkas)

| ID     | Kategori            | Kebutuhan / kriteria                                                                                  |
| ------ | ------------------- | ----------------------------------------------------------------------------------------------------- |
| NFR-01 | Keamanan dasar      | Autentikasi Admin, proteksi CSRF Laravel, validasi input server-side, dan isolasi notifikasi per pasien. |
| NFR-02 | Ramah Lansia        | Font besar (`Atkinson Hyperlegible`), kontras tinggi, tombol jelas, tanpa navigasi berbelit.          |
| NFR-03 | Kinerja             | Halaman dimuat cepat (≤3 detik) dan pengiriman notifikasi tidak membuat antarmuka macet.              |
| NFR-04 | Kemudahan Perawatan | Struktur kode dan database seminimal mungkin (5 tabel inti) agar mudah diselesaikan dan diuji di Desember. |

---

## 9. Kebutuhan Data (5 Tabel Inti)

Skema database dipangkas dari 9 tabel menjadi hanya **5 tabel** dengan pemisahan eksplisit antara `admins` dan `patients`, serta mencakup relasi **1:1**, **1:N / N:1**, dan **M:N** (detail diagram lihat [ERD_v2.md](file:///Users/didarmuktafabillah/Documents/EXPOsmt3/PULIH/ERD_v2.md)):

| Tabel                     | Isi utama                                                                                                                                      |
| ------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| `admins`                  | `id` (PK), `nama`, `email` (UK), `kata_sandi`, `created_at`, `updated_at`                                                                      |
| `patients`                | `id` (PK), `nama_lengkap`, `tanggal_lahir`, `kontak` (No. HP / Telegram Chat ID), `created_at`, `updated_at`                                   |
| `patient_accounts`        | `id` (PK), `id_pasien` (FK, UK → `patients.id`), `username` (UK), `kata_sandi`, `status` (`active`/`inactive`), `diaktivasi_pada`              |
| `notifications`           | `id` (PK), `id_admin` (FK → `admins.id`), `judul`, `pesan`, `kanal` (`web`/`telegram`), `created_at`                                           |
| `notification_recipients` | `id` (PK), `id_notifikasi` (FK → `notifications.id`), `id_pasien` (FK → `patients.id`), `status_kirim` (`queued`/`sent`/`failed`), `dikirim_pada`, `dibaca_pada` |

---

## 10. Antarmuka / Halaman Minimum

| Peran  | Halaman Minimum                                                                                         |
| ------ | ------------------------------------------------------------------------------------------------------- |
| Pasien | 1. **Daftar & Aktivasi Akun** (form singkat buat akun langsung aktif)<br>2. **Login Pasien** (masuk dari akun aktivasi)<br>3. **Kotak Masuk Notifikasi** (langsung menampilkan kartu notifikasi terbaru dari Admin dengan huruf besar) |
| Admin  | 1. **Login Admin**<br>2. **Dashboard Kirim Notifikasi** (pilih pasien aktif + form kirim cepat + riwayat status pengiriman) |

---

## 11. Rancangan Teknis Ringkas

- **Frontend:** HTML, CSS, JavaScript, Laravel Blade (palet Ocean Blue `#0077B6`, latar `#F0F8FF`, font `Atkinson Hyperlegible`).
- **Backend:** Laravel (PHP) — pendaftaran & aktivasi akun pasien, login pasien & admin, endpoint kirim & terima notifikasi, integrasi Bot Telegram (opsional via HTTP client Laravel).
- **Database:** PostgreSQL (5 tabel inti: `admins`, `patients`, `patient_accounts`, `notifications`, `notification_recipients`).

```mermaid
flowchart TD
    A[Browser Admin] --> C[Laravel Backend]
    B[Browser Pasien] --> C
    C --> D[(PostgreSQL: 5 Tabel)]
    C --> E[Bot Telegram / Web Inbox]
    E --> F[Pasien Menerima Notifikasi]
```

---

## 12. Jadwal Pengerjaan Ringkas (Desember 2026)

| Tahap                 | Target Waktu         | Output Utama                                                          |
| --------------------- | -------------------- | --------------------------------------------------------------------- |
| Finalisasi Revisi v2.0 | 8–9 Desember 2026    | Pengesahan PRD v2.0, ERD v2.0 (5 tabel), dan pemangkasan route/UI lama. |
| Implementasi Backend  | 10–13 Desember 2026  | Migrasi 5 tabel, daftar & aktivasi akun pasien, login pasien/admin, kirim & log notifikasi. |
| Implementasi Frontend | 12–16 Desember 2026  | Halaman daftar/aktivasi & login pasien, kotak masuk notifikasi ramah lansia, dan panel kirim notifikasi Admin. |
| Testing & Finalisasi  | 17–20 Desember 2026  | Uji daftar/aktivasi, login pasien, kirim/terima notifikasi, perbaikan bug, siap demo/pengumpulan tugas. |

---

## 13. Riwayat Perubahan

| Versi | Tanggal          | Perubahan                                                                                                                                                                   |
| ----- | ---------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1.0–1.4 | Okt–Nov 2026   | Versi awal hingga 8 fitur inti lengkap (booking, jadwal kontrol, antrean, kehadiran, riwayat medis, rujukan).                                                               |
| **2.0** | **8 Desember 2026** | **Penyederhanaan besar (pivot MVP):** Menghapus seluruh fitur booking, jadwal kontrol, antrean, verifikasi kehadiran, riwayat kontrol, dokter, dan rujukan demi efisiensi waktu pengerjaan tugas Desember 2026. Fokus 100% pada alur **Pasien daftar & langsung aktivasi akun → Pasien login → Admin mengirim notifikasi ke Pasien → Pasien menerima notifikasi** dengan 5 tabel database (`admins`, `patients`, `patient_accounts`, `notifications`, `notification_recipients`) yang mencakup relasi 1:1, 1:N/N:1, dan M:N. |
