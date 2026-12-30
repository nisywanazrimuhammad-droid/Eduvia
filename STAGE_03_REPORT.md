# STAGE 03 REPORT — BACKEND PROJECT INITIALIZATION (EDUVIA)

**Tanggal:** 16 Desember 2026  
**Lokasi Laporan:** `D:\EDUVIA_UAS\STAGE_03_REPORT.md`  
**Status Stage 03:** Selesai & Terverifikasi

---

## 1. Kondisi Lingkungan Sebelum Pengerjaan

Hasil pemeriksaan awal sebelum pembuatan proyek Laravel 12:
- **Sistem Operasi:** Windows.
- **PHP Executable:** `C:\xampp\php\php.exe` (`PHP 8.2.12 (cli)`).
- **Ekstensi PHP Inti Laravel 12:** Seluruh ekstensi yang dibutuhkan (`bcmath`, `ctype`, `curl`, `dom`, `fileinfo`, `filter`, `hash`, `intl`, `json`, `mbstring`, `openssl`, `pcre`, `PDO`, `pdo_mysql`, `session`, `tokenizer`, `xml`, `zip`, `zlib`) tersedia dan aktif.
- **XAMPP:** Terinstal di `C:\xampp` (`xampp-control.exe` tersedia).
- **Layanan Apache & MySQL/MariaDB Awal:** Keduanya dalam kondisi belum berjalan (`stopped`), dan port `3306` serta `80` dalam keadaan bebas.
- **Ruang Penyimpanan:**
  - Drive `D:`: **230.35 GB** kosong (`19.65 GB` terpakai).
  - Drive `C:`: **3.13 GB** kosong (`221.58 GB` terpakai).
- **Folder Tujuan Awal:** `D:\EDUVIA_UAS` dan `D:\EDUVIA_UAS\eduvia_backend` belum ada (bersih dari konflik file).
- **Proyek Flutter Existing:** Tetap berada di `C:\Users\LOQ\Documents\flutter_app - pelajar` tanpa disentuh.

---

## 2. Versi PHP dan Composer yang Digunakan

- **PHP CLI:** `PHP 8.2.12 (cli) (built: Oct 24 2023 21:15:15) (ZTS Visual C++ 2019 x64)` (`C:\xampp\php\php.exe`).
- **Composer:** `Composer version 2.10.3`.
- **Laravel Global Installer:** Tidak digunakan (tidak terpasang); instalasi dilakukan menggunakan `composer create-project`.

---

## 3. Versi Laravel yang Berhasil Dipasang

- **Skeleton Proyek (`composer.json`):** `laravel/laravel` (`v12.0.0`, `"laravel/framework": "^12.0"`).
- **Versi Framework Terpasang (`php artisan --version`):** **`Laravel Framework 12.77.0`**.
- **Paket Inti Lainnya:** `laravel/tinker` (`v2.11.1`), `laravel/pail` (`v1.3.0`), `laravel/pint` (`v1.30.7`), `phpunit/phpunit` (`v11.5.58`).

---

## 4. Lokasi Proyek Laravel

- **Folder Utama UAS:** `D:\EDUVIA_UAS`
- **Folder Backend Laravel 12:** `D:\EDUVIA_UAS\eduvia_backend`
- **Proyek Flutter (Terpisah & Aman):** `C:\Users\LOQ\Documents\flutter_app - pelajar`

---

## 5. Status MariaDB / MySQL

- **Status Layanan:** **Running** (dinyalakan oleh pengguna melalui XAMPP Control Panel; proses `mysqld` aktif pada port `3306` di `127.0.0.1`).
- **Versi Database Server:** `10.4.32-MariaDB`.
- **Konfigurasi Server Terukur:**
  - `innodb_default_row_format`: `dynamic`
  - `character_set_server`: `utf8mb4`

---

## 6. Status Database `eduvia_db`

- **Pemeriksaan Awal:** Database `eduvia_db` sebelumnya belum ada (`SHOW DATABASES LIKE 'eduvia_db'` kosong).
- **Tindakan:** Database `eduvia_db` dibuat baru tanpa mengubah database proyek lain dengan perintah:
  `CREATE DATABASE IF NOT EXISTS eduvia_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;`
- **Tabel Terpasang Saat Ini (Hasil Migrasi Bawaan Laravel):**
  - `migrations`
  - `users`
  - `password_reset_tokens`
  - `sessions`
  - `cache`
  - `cache_locks`
  - `jobs`
  - `job_batches`
  - `failed_jobs`
  *(Belum ada tabel aplikasi Eduvia pada tahap ini sesuai batasan Stage 03).*

---

## 7. Status Koneksi Laravel ke Database

- **Status:** **Terhubung & Terverifikasi.**
- **Konfigurasi `.env` (tanpa menampilkan kredensial sensitif):**
  - `DB_CONNECTION=mysql`
  - `DB_HOST=127.0.0.1`
  - `DB_PORT=3306`
  - `DB_DATABASE=eduvia_db`
  - `DB_USERNAME` dan `DB_PASSWORD` disesuaikan dengan konfigurasi lokal MariaDB XAMPP.
- **Bukti Verifikasi:**
  - `php artisan tinker --execute="..."` mengembalikan: `Driver: mysql | Database: eduvia_db | Version: 10.4.32-MariaDB`.
  - `php artisan config:clear` berhasil.

---

## 8. Hasil Pengujian Laravel

1. **Kelengkapan File Inti & `APP_KEY`:**
   - File `artisan`, `composer.json`, `composer.lock`, `bootstrap/app.php`, `config/database.php`, `.env`, dan folder `vendor/` tersedia lengkap.
   - `APP_KEY` sudah ter-generate di file `.env`.
   - `php artisan about` berjalan normal dan menampilkan `Laravel Version 12.77.0`, `PHP Version 8.2.12`, `Database: mysql`, `Environment: local`.
2. **Migrasi Bawaan Laravel (`php artisan migrate --no-interaction`):**
   - `0001_01_01_000000_create_users_table` — `[1] Ran` (`53.43ms DONE`)
   - `0001_01_01_000001_create_cache_table` — `[1] Ran` (`15.88ms DONE`)
   - `0001_01_01_000002_create_jobs_table` — `[1] Ran` (`46.71ms DONE`)
   - `php artisan migrate:status` mengonfirmasi ketiga migrasi berstatus `[1] Ran`.
3. **Pengujian Development Server & Halaman Utama (`php artisan serve`):**
   - Server dijalankan sementara di `http://127.0.0.1:8000` dan diuji dengan HTTP request lokal (`Invoke-WebRequest`).
   - **Hasil:** `HTTP Status: 200`, halaman utama Welcome Laravel termuat (`Contains Laravel: True`, `Content Length: 80650` bytes), lalu proses server sementara dihentikan kembali dengan bersih.
4. **Catatan Pengujian PHPUnit (`phpunit.xml`):**
   - Tidak dijalankan karena `phpunit.xml` bawaan mengomentari konfigurasi SQLite in-memory sehingga berisiko menyentuh database aktif `eduvia_db` jika ada tes yang memakai trait reset database.

---

## 9. Daftar File atau Konfigurasi yang Dibuat atau Diubah

- **Dibuat:**
  - `D:\EDUVIA_UAS\` (direktori utama proyek UAS)
  - `D:\EDUVIA_UAS\eduvia_backend\` (seluruh kerangka proyek Laravel 12.77.0 hasil `composer create-project`)
  - Database MariaDB `eduvia_db` (`utf8mb4_unicode_ci`) berisi 9 tabel bawaan Laravel
  - `D:\EDUVIA_UAS\STAGE_03_REPORT.md` (laporan ini)
- **Diubah:**
  - `D:\EDUVIA_UAS\eduvia_backend\.env` (pengaturan `DB_CONNECTION`, `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD` dari default `sqlite` ke `mysql` / `eduvia_db`)
- **Tidak Diubah:**
  - Proyek Flutter di `C:\Users\LOQ\Documents\flutter_app - pelajar` tidak diubah sedikit pun.
  - Database XAMPP lain tidak diubah.
  - Konfigurasi global PHP, Composer, dan XAMPP tidak diubah.

---

## 10. Kendala yang Ditemukan

1. **`php artisan db:show` pada MariaDB 10.4.32 XAMPP:**
   - Ketika menjalankan `php artisan db:show`, muncul exception `SQLSTATE[42S02]: Base table or view not found: 1146 Table 'performance_schema.session_status' doesn't exist`.
   - **Penyebab:** Pada MariaDB 10.4 bawaan XAMPP, `performance_schema` dalam kondisi nonaktif secara default, sedangkan perintah diagnostik `db:show` Laravel 12 melakukan query ke `performance_schema.session_status` untuk membaca jumlah koneksi aktif (`threads_connected`).
   - **Dampak & Solusi:** Tidak memengaruhi koneksi database aplikasi maupun migrasi (`migrate` dan `DB::select` berjalan 100% normal). Jika suatu saat ingin menggunakan `db:show` tanpa pesan tersebut, `DB_CONNECTION=mariadb` dapat dipertimbangkan pada tahap konfigurasi lanjutan, atau abaikan karena hanya terjadi pada perintah CLI diagnostik `db:show`.
2. **Catatan Ruang Disk Drive `C:` (`3.13 GB` bebas):**
   - Meskipun proyek backend sudah ditempatkan aman di Drive `D:` (`230.35 GB` bebas), cache Composer dan file data XAMPP berada di Drive `C:`, sehingga perlu dipantau pada tahap instalasi paket berikutnya.
3. **Catatan `composer create-project` Awal:**
   - Saat instalasi awal dengan default `.env` (`sqlite`), Composer secara otomatis menjalankan migrasi ke `database/database.sqlite` sebelum `.env` diarahkan ke `eduvia_db`. File SQLite awal tersebut tidak memengaruhi koneksi `eduvia_db` yang sekarang aktif di `.env`.

---

## 11. Hal yang Belum Dikerjakan (Sesuai Batasan Stage 03)

- Pembuatan tabel-tabel aplikasi Eduvia (`categories`, `courses`, `lessons`, `cart_items`, `payments`, `enrollments`, `notifications`, `device_tokens`, dan penyesuaian kolom mahasiswa di `users`).
- Pemasangan dan konfigurasi **Laravel Sanctum** (`php artisan install:api`).
- Pembuatan **REST API** (Auth, Profile, Courses, Cart, Checkout, My Courses, Notifications).
- Pemasangan template **AdminLTE** dan pembuatan **Dashboard Admin Laravel Blade**.
- Pemasangan & konfigurasi **Firebase** (Auth & FCM) baik di Laravel maupun di Flutter.
- Perubahan atau integrasi kode pada proyek Flutter (`C:\Users\LOQ\Documents\flutter_app - pelajar`).
- Pemasangan Postman atau pengujian endpoint API.

---

## 12. Rekomendasi Langkah Selanjutnya

1. **Stage 04 — Desain & Migrasi Database Eduvia + Seeder:**
   - Mengaktifkan `Schema::defaultStringLength(191)` bila diperlukan untuk indeks unik `utf8mb4` di MariaDB 10.4.
   - Membuat migration dan model Eloquent untuk `users` (ditambah kolom `firebase_uid`, `nim`, `fakultas`, `jurusan`, `role`, `notification_enabled`), `categories`, `courses`, `lessons`, `cart_items`, `payments`, `enrollments`, `notifications`, dan `device_tokens`, beserta seeder 11 kursus awal Eduvia.
2. **Stage 05 — Setup API (`php artisan install:api` / Laravel Sanctum) & REST API:**
   - Membangun endpoint autentikasi, katalog, keranjang, checkout, kursus saya, profil, dan notifikasi, lalu mengujinya.
3. **Stage 06 — Dashboard Admin (Laravel Blade + AdminLTE):**
   - Membangun panel admin untuk pengelolaan kategori, kursus, video materi, transaksi, pengguna, dan pengiriman notifikasi.
4. **Stage 07 — Integrasi Firebase & Flutter:**
   - Menghubungkan Flutter ke REST API Laravel, Firebase Auth, dan Firebase Cloud Messaging.
