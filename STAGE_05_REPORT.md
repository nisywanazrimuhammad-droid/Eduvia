# STAGE 05 REPORT — LARAVEL SANCTUM, SEEDER & REST API (EDUVIA)

**Tanggal:** 17 Desember 2026  
**Lokasi Backend:** `D:\EDUVIA_UAS\eduvia_backend`  
**Dokumentasi API:** `D:\EDUVIA_UAS\API_DOCUMENTATION.md`  
**Laporan:** `D:\EDUVIA_UAS\STAGE_05_REPORT.md`  
**Status Stage 05:** Selesai & Terverifikasi

---

## 1. Hasil Audit Backend

Sebelum melakukan perubahan kode pada Stage 05:
- **Database `eduvia_db`:** Berisi seluruh 21 tabel hasil Stage 03 & Stage 04 (`16` batch migrasi berstatus `Ran`), dengan `mysqld` XAMPP berjalan pada `127.0.0.1:3306`.
- **Routing & Dependensi Awal:** `composer.json` hanya memuat `laravel/framework: ^12.0` (`12.77.0`) dan `laravel/tinker: ^2.10.1`. `laravel/sanctum` dan `routes/api.php` sebelumnya belum tersedia.
- **Konfigurasi Testing:** Ekstensi `pdo_sqlite` terverifikasi aktif di `PHP 8.2.12`, sementara `phpunit.xml` sebelumnya masih mengomentari `DB_CONNECTION=sqlite` dan `DB_DATABASE=:memory:`. Diaktifkan pada Stage 05 agar seluruh automated test berjalan terisolasi tanpa menyentuh `eduvia_db`.
- **Proyek Flutter:** Tetap aman di `C:\Users\LOQ\Documents\flutter_app - pelajar` tanpa modifikasi apa pun.

---

## 2. Status Instalasi Laravel Sanctum

- **Paket Terpasang:** `laravel/sanctum` **`v4.5.0`** melalui perintah resmi Laravel 12:
  `php artisan install:api --without-migration-prompt --no-interaction`.
- **Konfigurasi & Migrasi:**
  - `bootstrap/app.php` mendaftarkan `routes/api.php` serta middleware alias `'active'` (`EnsureUserIsActive`) dan `'role'` (`EnsureRole`).
  - `config/sanctum.php` dan `database/migrations/2026_12_17_135542_create_personal_access_tokens_table.php` diterbitkan dan dijalankan aman (`php artisan migrate`).
  - Trait `Laravel\Sanctum\HasApiTokens` ditambahkan ke `App\Models\User`.
- **Keamanan Autentikasi Tahap Ini:** Tidak ada endpoint login palsu. Pengujian memakai `Sanctum::actingAs(...)` dan token uji pada SQLite `:memory:`. Integrasi verifikasi Firebase ID Token akan ditambahkan pada tahap integrasi Firebase.

---

## 3. Endpoint yang Berhasil Dibuat (`21` Routes di `/api/v1`)

- **Publik:**
  - `GET /api/v1/categories`
  - `GET /api/v1/courses`
  - `GET /api/v1/courses/search`
  - `GET /api/v1/courses/{id}`
- **Terlindungi (`auth:sanctum` + `active`):**
  - `GET /api/v1/auth/me`
  - `POST /api/v1/auth/logout`
  - `GET /api/v1/courses/{id}/lessons`
  - `GET /api/v1/lessons/{id}`
  - `GET /api/v1/cart`
  - `POST /api/v1/cart/items`
  - `PUT /api/v1/cart/items/{id}`
  - `DELETE /api/v1/cart/items/{id}`
  - `POST /api/v1/orders` *(tambahan limiter `throttle:api-orders`)*
  - `GET /api/v1/orders`
  - `GET /api/v1/orders/{id}`
  - `GET /api/v1/my-courses`
  - `GET /api/v1/my-courses/{id}`
  - `GET /api/v1/lessons/{id}/progress`
  - `POST /api/v1/lessons/{id}/progress`
  - `GET /api/v1/notifications`
  - `PUT /api/v1/notifications/{id}/read`

---

## 4. Seeder yang Dibuat

- **`database/seeders/EduviaSeeder.php`:** Mengisi data kategori dan kursus secara idempotent (`updateOrCreate` berdasarkan `slug` unik) tanpa `truncate` maupun menghapus data, merujuk langsung ke `lib/models/course_model.dart` (`Course.allCourses`, `Course.popularCourses`) dan kategori pada `ExploreCatalogScreen`.
- **`database/seeders/DatabaseSeeder.php`:** Diperbarui untuk memanggil `EduviaSeeder` dan menghapus pembuatan akun dummy `Test User`.

---

## 5. Jumlah Data Awal yang Dimasukkan (`eduvia_db`)

Verifikasi langsung pada `eduvia_db` setelah menjalankan `php artisan db:seed` sebanyak 2 kali berturut-turut:
- **`categories`:** `5` baris (`Programming`, `Design`, `Basis Data`, `Language`, `Lainnya`).
- **`courses`:** `11` baris (sesuai 11 kursus aktual di Flutter: 3 Programming `is_available = true`, 8 non-Programming `is_available = false`; 5 kursus bertanda `is_popular = true`).
- **`lessons`:** `0` baris (sengaja dikosongkan sesuai persetujuan karena materi/URL video asli belum tersedia di Flutter).
- **`users` & `orders`:** `0` baris (tidak ada kredensial/transaksi palsu pada database pengembangan).

---

## 6. Hasil Pengujian Otomatis & HTTP Live

1. **Automated Feature & Unit Tests (`php artisan test` di SQLite `:memory:`):**
   - **Hasil:** **`11 passed (124 assertions)`** dalam `3.09s`, 0 error, 0 warning.
   - Mencakup `ExampleTest` (Unit & Feature), `EduviaDatabaseSchemaTest` (`2` test), dan `EduviaApiV1Test` (`7` test): kategori, katalog, pagination, search/filter, detail kursus + 404, auth Sanctum + active middleware + logout, CRUD keranjang + kepemilikan, pembuatan pesanan (harga dari DB, pencegahan pesanan ganda, status `pending`) + kepemilikan, akses materi (wajib enrollment untuk berbayar) + my-courses + progres belajar otomatis, serta notifikasi + kepemilikan.
2. **Pengujian HTTP Live terhadap `eduvia_db` (`php artisan serve` pada `http://127.0.0.1:8000`):**
   - `GET /api/v1/categories` → `200 OK` (`success=True`, `5` kategori).
   - `GET /api/v1/courses?per_page=5` → `200 OK` (`5` item per halaman, `total=11`).
   - `GET /api/v1/courses/search?q=Mobile` → `200 OK` (`Pemrograman Mobile`, `id=2`).
   - `GET /api/v1/courses/2` → `200 OK` (`Pemrograman Mobile`, `price=199000`).
   - `GET /api/v1/cart` (tanpa token) → `401 Unauthorized` JSON konsisten.
3. **Verifikasi Isolasi Database:** `eduvia_db` tetap bersih setelah test (`users=0`, `orders=0`, `lessons=0`, `categories=5`, `courses=11`).

---

## 7. Status Keamanan dan Validasi

- **Form Request Validation:** Seluruh endpoint input memakai `FormRequest` khusus (`CourseIndexRequest`, `StoreCartItemRequest`, `UpdateCartItemRequest`, `StoreOrderRequest`, `UpdateLessonProgressRequest`).
- **Exception & Format Error JSON Terstandar:** Diatur di `bootstrap/app.php` untuk seluruh path `api/*` (401, 403, 404, 405, 422, 429, 500) tanpa menampilkan stack trace pada response API.
- **Anti Manipulasi Harga & Duplikasi Order:** `OrderService` menghitung nominal transaksi murni dari database (`courses.price`), mempertahankan status `pending`, dan menolak pembuatan pesanan pending ganda (`409 Conflict`) dalam `DB::transaction`.
- **Pembatasan Kepemilikan Data (IDOR Protection):** Seluruh operasi `CartItem`, `Order`, `Enrollment`, `LearningProgress`, dan `AppNotification` memverifikasi kepemilikan `user_id === $request->user()->id` (`403 Forbidden` bila tidak cocok).
- **Rate Limiting:** `throttle:api` (60/menit) dan `throttle:api-orders` (15/menit).

---

## 8. Dokumentasi yang Dibuat

- `D:\EDUVIA_UAS\API_DOCUMENTATION.md` — Dokumentasi lengkap endpoint `/api/v1`, parameter, contoh JSON request/response, status code, keamanan Sanctum, persiapan Firebase, dan cara menjalankan backend lokal.
- `D:\EDUVIA_UAS\STAGE_05_REPORT.md` — Laporan hasil Stage 05 ini.

---

## 9. Kendala yang Ditemukan

1. **`use Throwable;` pada `bootstrap/app.php`:** Sempat memicu `PHP Warning: The use statement with non-compound name 'Throwable' has no effect` karena file `bootstrap/app.php` berada di global namespace. Sudah diperbaiki dan warning hilang sepenuhnya.
2. **Perbedaan ID Awal Seed di `eduvia_db`:** Akibat transaksi rollback pada pengujian Stage 04 sebelumnya, `AUTO_INCREMENT` tabel `courses` dimulai pada `id=2` (bukan `1`). Hal ini wajar pada MariaDB InnoDB dan seluruh API bekerja dinamis berdasarkan ID aktual di database.
3. **Ketiadaan Data Materi (`lessons`) di Flutter:** Karena aplikasi Flutter belum memiliki judul video/URL materi asli, tabel `lessons` di `eduvia_db` dibiarkan kosong (`0` baris), sementara alur akses materi & progres diuji penuh menggunakan database SQLite `:memory:`.

---

## 10. Fitur yang Belum Dikerjakan (Sesuai Batasan Stage 05)

- Integrasi **Firebase Authentication** (`POST /api/v1/auth/firebase`, verifikasi Firebase ID Token, dan Google Sign-In).
- Konfirmasi pembayaran / integrasi payment gateway (endpoint konfirmasi bayar untuk mengubah order `pending` → `paid` dan menerbitkan `Enrollment`).
- Integrasi **Firebase Cloud Messaging (FCM)** aktif & endpoint manajemen `device_tokens`.
- Pembuatan **Dashboard Admin (Laravel Blade + AdminLTE)** untuk mengelola kursus, materi `lessons`, pesanan, pembayaran, dan notifikasi.
- Perubahan kode atau koneksi API pada proyek **Flutter**.

---

## 11. Rekomendasi Stage 06

1. **Dashboard Admin (Laravel Blade + AdminLTE):**
   - Bangun panel admin untuk CRUD kategori, kursus, dan **materi pembelajaran (`lessons`)** sehingga materi video asli dapat langsung diisi lewat UI web admin tanpa mengarang data.
   - Tambahkan modul konfirmasi pembayaran / persetujuan transaksi (`orders` + `payments` → menerbitkan `enrollments`).
2. **Integrasi Firebase Authentication & Sinkronisasi User:**
   - Tambahkan endpoint pertukaran Firebase ID Token (`POST /api/v1/auth/firebase`) dan registrasi data akademik mahasiswa ke tabel `users` untuk menerbitkan token Sanctum.
3. **Integrasi FCM & Device Tokens:**
   - Tambahkan endpoint `/api/v1/device-tokens` serta layanan pengiriman push notification dari Laravel ke FCM.
