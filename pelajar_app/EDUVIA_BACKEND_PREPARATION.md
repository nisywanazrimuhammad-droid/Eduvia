# PERSIAPAN LINGKUNGAN BACKEND — EDUVIA UAS (TAHAP 02)

**Tanggal Pemeriksaan:** 16 Desember 2026  
**Direktori Kerja Saat Ini:** `c:\Users\LOQ\Documents\flutter_app - pelajar`  
**Status:** Persiapan & Perencanaan (Read-only terhadap proyek Flutter, XAMPP, dan database; belum ada instalasi atau pembuatan proyek/database).

---

## 1. Kondisi Lingkungan Pengembangan

Hasil pemeriksaan langsung pada mesin Windows saat ini:

- **PHP CLI:** Tersedia di `C:\xampp\php\php.exe` dan terdaftar di `PATH` sistem. Seluruh ekstensi inti yang dibutuhkan Laravel (`bcmath`, `ctype`, `curl`, `dom`, `fileinfo`, `intl`, `json`, `mbstring`, `openssl`, `pcre`, `PDO`, `pdo_mysql`, `tokenizer`, `xml`, `zip`, `zlib`) sudah aktif.
- **Composer:** Tersedia secara global melalui `C:\Users\LOQ\AppData\Local\ComposerSetup\bin\composer.bat`.
- **XAMPP:** Terinstal di `C:\xampp` (versi paket `8.2.12-0`), lengkap dengan `xampp-control.exe`, Apache, PHP, phpMyAdmin, dan MariaDB.
- **Status Layanan Database & Web Server Saat Pemeriksaan:**
  - Proses `mysqld`, `httpd`, dan `xampp-control` sedang **tidak berjalan**.
  - Port `3306` (MySQL/MariaDB) dan port `80` (Apache) dalam keadaan **kosong/bebas** (tidak ada konflik layanan lain).
  - File konfigurasi `C:\xampp\mysql\bin\my.ini` dan direktori `C:\xampp\mysql\data` tersedia, sehingga MariaDB siap dijalankan melalui XAMPP Control Panel saat tahap implementasi disetujui.
- **Laravel Global Installer:** **Belum terinstal** (`laravel` tidak ditemukan di `PATH` maupun di `%APPDATA%\Composer\vendor\bin\laravel.bat`). Proyek Laravel tetap dapat dibuat secara standar menggunakan `composer create-project laravel/laravel`.
- **Postman:** Aplikasi desktop Postman **belum terinstal** pada sistem (tidak ditemukan di `%LOCALAPPDATA%`, `Program Files`, Start Menu, maupun Windows Uninstall Registry).
- **Node.js & npm:** Node.js `v26.14.0` terinstal, namun pemanggilan `npm` langsung di PowerShell terkena pembatasan ExecutionPolicy (`npm.ps1 cannot be loaded`). Jika perlu menjalankan npm, dapat memakai `npm.cmd` atau Command Prompt (`cmd`).
- **Ruang Penyimpanan Disk:**
  - **Drive `C:`:** Terpakai `220.47 GB`, **Tersisa `4.24 GB`** (kritis/sangat terbatas).
  - **Drive `D:`:** Terpakai `15.33 GB`, **Tersisa `234.67 GB`** (sangat lega).

---

## 2. Versi Perangkat Lunak yang Tersedia

| Komponen | Status | Versi / Lokasi Terdeteksi |
|---|---|---|
| **PHP (CLI)** | Tersedia | `PHP 8.2.12 (cli)` (`C:\xampp\php\php.exe`) |
| **Composer** | Tersedia | `Composer 2.10.3` (`C:\Users\LOQ\AppData\Local\ComposerSetup\bin\composer.bat`) |
| **XAMPP** | Tersedia | `XAMPP 8.2.12-0` (`C:\xampp\xampp-control.exe`) |
| **Database (MariaDB/MySQL)** | Tersedia (Belum aktif) | `10.4.32-MariaDB` (`C:\xampp\mysql\bin\mysqld.exe`, client `Ver 15.1 Distrib 10.4.32-MariaDB`) |
| **Laravel Installer CLI** | Tidak Tersedia | Belum terinstal secara global |
| **Postman Desktop** | Tidak Tersedia | Belum terinstal di sistem |
| **Node.js** | Tersedia | `v26.14.0` (`npm.ps1` diblokir ExecutionPolicy, gunakan `npm.cmd`) |
| **Disk Drive `C:`** | Terbatas | `4.24 GB` bebas dari total ~`224.71 GB` |
| **Disk Drive `D:`** | Tersedia Luas | `234.67 GB` bebas dari total ~`250.00 GB` |

---

## 3. Kesesuaian Versi PHP dengan Laravel

Dengan **PHP 8.2.12** dan **Composer 2.10.3** yang terpasang:

| Versi Laravel | Syarat PHP Minimum | Kompatibilitas dengan PHP `8.2.12` | Catatan Teknis |
|---|---|---|---|
| **Laravel 9.x** | PHP `^8.0.2` | Kompatibel | Sudah *End-of-Life* (dukungan keamanan berakhir Februari 2024). Tidak disarankan untuk proyek baru kecuali diwajibkan. |
| **Laravel 10.x** | PHP `^8.1` | **Sangat Kompatibel** | Stabil penuh di PHP `8.2.12` dan `MariaDB 10.4.32`. Struktur klasik (`routes/api.php`, Laravel Sanctum siap pakai), serta dukungan luas paket AdminLTE (`jeroennoten/laravel-adminlte` maupun integrasi AdminLTE 3 Blade). |
| **Laravel 11.x** | PHP `^8.2` | **Kompatibel** | PHP `8.2.12` memenuhi batas minimal. Namun `routes/api.php` dan Sanctum harus diaktifkan manual via `php artisan install:api`, serta struktur `bootstrap/app.php` berbeda dari pola klasik. |
| **Laravel 12.x** | PHP `^8.2` | Kompatibel (dengan catatan) | Versi sangat baru; sebagian paket pihak ketiga dan template AdminLTE komunitas terkadang membutuhkan penyesuaian versi. |

---

## 4. Rekomendasi Versi Laravel

**Rekomendasi Utama: Laravel 10.x (`laravel/laravel:^10.0`)**

Alasan pemilihan **Laravel 10.x**:
1. Memenuhi syarat tugas (**minimal Laravel 9**).
2. Kompatibilitas optimal dengan **PHP 8.2.12** dan **MariaDB 10.4.32** bawaan XAMPP `8.2.12-0` tanpa risiko *breaking change* toolchain terbaru.
3. **Laravel Sanctum** dan `routes/api.php` tersedia langsung sejak awal instalasi sehingga mempercepat pembuatan REST API.
4. Ekosistem **AdminLTE 3 + Laravel Blade** (baik menggunakan paket `jeroennoten/laravel-adminlte` maupun aset statis AdminLTE di `public/adminlte/`) sangat stabil dan minim konflik build frontend.

*(Alternatif: **Laravel 11.x** dapat dipilih jika diinginkan versi yang lebih mutakhir, dengan catatan menjalankan `php artisan install:api` setelah inisialisasi proyek).*

---

## 5. Rencana Struktur Backend & Workspace

### A. Rencana Struktur Proyek Terpisah (`EDUVIA_UAS/`)

Proyek Flutter existing (`flutter_app - pelajar`) **tidak diubah, tidak dipindahkan, dan tidak diganti namanya**. Backend akan dibangun terpisah dalam struktur yang direncanakan sebagai berikut:

```text
EDUVIA_UAS/
├── flutter_app - pelajar/       # Proyek Flutter existing (tidak dipindahkan/diubah selama tahap persiapan)
├── eduvia_backend/              # Proyek Laravel 10.x + Blade AdminLTE + REST API (baru)
└── dokumentasi/                 # Dokumentasi API (Postman collection/OpenAPI), ERD, & laporan UAS
```

> **Catatan Ruang Penyimpanan:** Karena Drive `C:` hanya menyisakan **4.24 GB**, penempatan folder `EDUVIA_UAS/` / `eduvia_backend/` sangat disarankan memanfaatkan **Drive `D:`** (234.67 GB bebas) atau memastikan pembersihan disk `C:` terlebih dahulu sebelum `composer create-project`. Proyek `flutter_app - pelajar/` tetap berada di lokasi asalnya hingga ada instruksi lebih lanjut dari pengguna.

### B. Rencana Struktur Internal `eduvia_backend/`

```text
eduvia_backend/
├── app/
│   ├── Http/
│   │   ├── Controllers/
│   │   │   ├── Api/
│   │   │   │   ├── AuthController.php          # Register, Login, Firebase Login, Logout
│   │   │   │   ├── ProfileController.php       # Profil mahasiswa, update sandi, switch notifikasi
│   │   │   │   ├── CategoryController.php      # Daftar kategori kursus
│   │   │   │   ├── CourseController.php        # Katalog, filter, pencarian, detail & lessons
│   │   │   │   ├── CartController.php          # Kelola keranjang per user
│   │   │   │   ├── CheckoutController.php      # Checkout & pembayaran
│   │   │   │   ├── MyCourseController.php      # Kursus terbeli & akses video materi
│   │   │   │   ├── NotificationController.php  # Riwayat notifikasi & mark-as-read
│   │   │   │   └── DeviceTokenController.php   # Registrasi/hapus token FCM perangkat
│   │   │   └── Admin/
│   │   │       ├── DashboardController.php     # Ringkasan statistik AdminLTE
│   │   │       ├── UserController.php          # Manajemen mahasiswa/pengguna
│   │   │       ├── CategoryController.php      # CRUD kategori
│   │   │       ├── CourseController.php        # CRUD kursus
│   │   │       ├── LessonController.php        # CRUD video materi per kursus
│   │   │       ├── PaymentController.php       # Verifikasi & riwayat transaksi
│   │   │       └── NotificationController.php  # Kirim broadcast/targeted FCM ke mahasiswa
│   │   ├── Middleware/
│   │   │   └── EnsureAdminRole.php             # Pembatasan akses dashboard admin
│   │   └── Requests/                           # FormRequest validasi API & Admin
│   ├── Models/
│   │   ├── User.php
│   │   ├── Category.php
│   │   ├── Course.php
│   │   ├── Lesson.php
│   │   ├── CartItem.php
│   │   ├── Enrollment.php
│   │   ├── Payment.php
│   │   ├── AppNotification.php
│   │   └── DeviceToken.php
│   └── Services/
│       ├── FirebaseAuthService.php             # Verifikasi Firebase ID Token dari Flutter
│       └── FcmService.php                      # Pengiriman push notification via FCM HTTP v1 API
├── database/
│   ├── migrations/
│   └── seeders/                                # Seeder 5 kategori & 11 kursus awal sesuai desain Figma
├── resources/
│   └── views/
│       ├── layouts/admin.blade.php             # Layout utama AdminLTE gratis
│       └── admin/                              # Dashboard, Courses, Lessons, Categories, Users, Payments, Notifications
├── routes/
│   ├── api.php                                 # Endpoint REST API + middleware auth:sanctum
│   └── web.php                                 # Route Admin Dashboard (Blade + AdminLTE)
└── storage/app/public/                         # Penyimpanan thumbnail kursus & media lokal
```

---

## 6. Rancangan Awal Database (MySQL / MariaDB)

Database baru direncanakan bernama **`eduvia_db`** (terpisah sepenuhnya dari database proyek lain).

### A. Daftar Tabel & Fungsi

1. **`users`**
   - **Fungsi:** Menyimpan data akun mahasiswa (pendaftar dari Flutter) dan akun admin (pengelola AdminLTE), sekaligus mendukung sinkronisasi login Firebase Auth (email/password & Google).
   - **Kolom Utama:** `id` (PK), `firebase_uid` (nullable, unique), `name` (nama mahasiswa), `nim` (nullable, unique), `fakultas` (nullable), `jurusan` (nullable), `email` (unique), `password` (nullable jika login via Google/Firebase saja atau hash Bcrypt), `role` (`enum: 'student', 'admin'`, default `'student'`), `notification_enabled` (boolean, default `true`), `remember_token`, `created_at`, `updated_at`.

2. **`categories`**
   - **Fungsi:** Menyimpan daftar kategori kursus yang ditampilkan di `HomeScreen` dan `ExploreCatalogScreen` (`Programming`, `Design`, `Basis Data`, `Language`, `Lainnya`).
   - **Kolom Utama:** `id` (PK), `name` (unique), `slug` (unique), `icon` (nama ikon/path), `is_active` (boolean, default `true`), `created_at`, `updated_at`.

3. **`courses`**
   - **Fungsi:** Menyimpan data master kursus untuk beranda, katalog, detail kursus, keranjang, dan transaksi.
   - **Kolom Utama:** `id` (PK), `category_id` (FK → `categories.id`), `title`, `slug` (unique), `instructor`, `description` (text), `summary` (text, nullable), `price` (unsigned integer), `original_price` (unsigned integer, nullable), `rating` (decimal 3,2, default `4.50`), `review_count` (unsigned integer, default `0`), `student_count` (unsigned integer, default `0`), `thumbnail` (string path/URL), `is_available` (boolean, default `true`), `updated_label` (string, nullable), `created_at`, `updated_at`.

4. **`lessons`**
   - **Fungsi:** Menyimpan daftar materi/video per kursus untuk menggantikan 3 kartu video statis di `CourseVideosScreen` dan video preview di `CourseDetailScreen`.
   - **Kolom Utama:** `id` (PK), `course_id` (FK → `courses.id` cascade delete), `title`, `description` (text, nullable), `video_url` (string), `duration_seconds` (unsigned integer, default `0`), `order_index` (unsigned integer), `is_preview` (boolean, default `false`), `created_at`, `updated_at`.

5. **`cart_items`** *(rekomendasi tambahan untuk menggantikan `AppService.cartItems` in-memory)*
   - **Fungsi:** Menyimpan kursus yang ditambahkan mahasiswa ke keranjang secara persisten per akun agar tidak bocor antar akun saat logout/login.
   - **Kolom Utama:** `id` (PK), `user_id` (FK → `users.id` cascade delete), `course_id` (FK → `courses.id` cascade delete), `created_at`, `updated_at`, dengan `UNIQUE(user_id, course_id)`.

6. **`payments`**
   - **Fungsi:** Mencatat transaksi pembayaran dari `CheckoutScreen` (mendukung 5 metode: `bca`, `bsi`, `cod`, `qris`, `mandiri`) beserta status pembayarannya.
   - **Kolom Utama:** `id` (PK), `user_id` (FK → `users.id`), `course_id` (FK → `courses.id`), `order_code` (unique, mis. `EDV-20261216-0001`), `amount` (unsigned integer), `payment_method` (`enum: 'bca', 'bsi', 'cod', 'qris', 'mandiri'`), `status` (`enum: 'pending', 'paid', 'failed', 'cancelled'`, default `'paid'`/`'pending'`), `paid_at` (timestamp nullable), `created_at`, `updated_at`.

7. **`enrollments`**
   - **Fungsi:** Menyimpan kepemilikan kursus mahasiswa setelah pembayaran berhasil (menggantikan `AppService.myPurchasedCourses`).
   - **Kolom Utama:** `id` (PK), `user_id` (FK → `users.id` cascade delete), `course_id` (FK → `courses.id` cascade delete), `payment_id` (FK → `payments.id` nullOnDelete), `progress_percent` (unsigned tinyint, default `0`), `status` (`enum: 'active', 'completed'`, default `'active'`), `enrolled_at` (timestamp), `created_at`, `updated_at`, dengan `UNIQUE(user_id, course_id)`.

8. **`notifications`**
   - **Fungsi:** Menyimpan riwayat notifikasi untuk ditampilkan pada `NotificationScreen` (menggantikan empty state statis) sekaligus log notifikasi yang dikirim via FCM.
   - **Kolom Utama:** `id` (PK), `user_id` (FK → `users.id` cascade delete, nullable untuk pengumuman global), `title`, `body` (text), `type` (string, mis. `'payment'`, `'course'`, `'promo'`), `payload` (json nullable), `is_read` (boolean, default `false`), `sent_at` (timestamp nullable), `created_at`, `updated_at`.

9. **`device_tokens`**
   - **Fungsi:** Menyimpan token FCM perangkat mahasiswa agar server Laravel dapat mengirim push notification ke perangkat spesifik (atau mencabut token saat logout/switch notifikasi dimatikan).
   - **Kolom Utama:** `id` (PK), `user_id` (FK → `users.id` cascade delete), `fcm_token` (string 255, unique/indexed), `platform` (`enum: 'android', 'ios', 'web'`), `last_used_at` (timestamp nullable), `created_at`, `updated_at`.

10. **`personal_access_tokens`** *(bawaan Laravel Sanctum)*
    - **Fungsi:** Menyimpan token Bearer API untuk autentikasi setiap request dari aplikasi Flutter.

### B. Ringkasan Relasi Antar Tabel

- `categories` (1) ──< (N) `courses`
- `courses` (1) ──< (N) `lessons`
- `users` (1) ──< (N) `cart_items` >── (1) `courses`
- `users` (1) ──< (N) `payments` >── (1) `courses`
- `users` (1) ──< (N) `enrollments` >── (1) `courses`
- `payments` (1) ──< (0..1) `enrollments`
- `users` (1) ──< (N) `notifications`
- `users` (1) ──< (N) `device_tokens`

---

## 7. Rencana REST API (`routes/api.php`)

Seluruh respons memakai format JSON konsisten (`success`, `message`, `data`, `errors`). Endpoint terproteksi menggunakan middleware `auth:sanctum`.

### A. Autentikasi & Profil Mahasiswa
| Method | Endpoint | Auth | Fungsi |
|---|---|---|---|
| `POST` | `/api/auth/register` | Public | Registrasi mahasiswa (`name`, `nim`, `fakultas`, `jurusan`, `email`, `password`, opsional `firebase_uid`) + terbitkan token Sanctum |
| `POST` | `/api/auth/login` | Public | Login email & password + terbitkan token Sanctum |
| `POST` | `/api/auth/firebase` | Public | Verifikasi Firebase ID Token (Email/Password atau Google Sign-In) & sinkronisasi/buat record `users` + terbitkan token Sanctum |
| `POST` | `/api/auth/logout` | Sanctum | Hapus token Sanctum aktif (dan opsional token FCM perangkat) |
| `GET` | `/api/profile` | Sanctum | Ambil data profil mahasiswa aktif (`name`, `nim`, `fakultas`, `jurusan`, `email`, `notification_enabled`) |
| `PUT` | `/api/profile/password` | Sanctum | Validasi sandi lama & perbarui sandi baru |
| `PATCH` | `/api/profile/notifications` | Sanctum | Simpan status toggle switch `"Notifikasi"` (`notification_enabled`) |

### B. Katalog Kursus & Materi Video
| Method | Endpoint | Auth | Fungsi |
|---|---|---|---|
| `GET` | `/api/categories` | Public | Daftar kategori aktif |
| `GET` | `/api/courses` | Public | Daftar kursus dengan query `?category=...&search=...&popular=1` |
| `GET` | `/api/courses/{id}` | Public | Detail kursus + preview lesson |
| `GET` | `/api/courses/{id}/lessons` | Sanctum | Daftar video materi kursus (memastikan user sudah memiliki `enrollment` aktif) |

### C. Keranjang, Checkout & Kursus Saya
| Method | Endpoint | Auth | Fungsi |
|---|---|---|---|
| `GET` | `/api/cart` | Sanctum | Ambil daftar kursus di keranjang user |
| `POST` | `/api/cart` | Sanctum | Tambah `course_id` ke keranjang (cegah duplikasi & cegah jika sudah dibeli) |
| `DELETE` | `/api/cart/{courseId}` | Sanctum | Hapus 1 kursus dari keranjang |
| `DELETE` | `/api/cart` | Sanctum | Bersihkan seluruh keranjang user |
| `POST` | `/api/checkout` | Sanctum | Buat transaksi `payments` (`course_id`, `payment_method`), buat `enrollments`, hapus dari `cart_items`, dan kirim notifikasi konfirmasi |
| `GET` | `/api/payments` | Sanctum | Riwayat pembayaran mahasiswa |
| `GET` | `/api/my-courses` | Sanctum | Daftar kursus yang sudah dibeli (`enrollments`) |
| `DELETE` | `/api/my-courses/{courseId}` | Sanctum | Hapus/keluarkan kursus dari daftar `Kursus Saya` (jika fitur hapus dipertahankan) |

### D. Notifikasi & FCM Device Token
| Method | Endpoint | Auth | Fungsi |
|---|---|---|---|
| `POST` | `/api/device-tokens` | Sanctum | Simpan / perbarui `fcm_token` dan `platform` perangkat |
| `DELETE` | `/api/device-tokens` | Sanctum | Hapus `fcm_token` saat logout |
| `GET` | `/api/notifications` | Sanctum | Ambil daftar notifikasi user untuk `NotificationScreen` |
| `PATCH` | `/api/notifications/{id}/read` | Sanctum | Tandai notifikasi sebagai sudah dibaca |

---

## 8. Potensi Kendala Instalasi & Teknis

1. **Ruang Disk Drive `C:` Kritis (`4.24 GB` Tersisa):**
   - Instalasi `eduvia_backend/` (termasuk folder `vendor/` Laravel + AdminLTE + library Google/Firebase), cache Composer (`%LOCALAPPDATA%\Composer`), serta file data MariaDB di `C:\xampp\mysql\data` dapat menghabiskan 300 MB–1 GB+ dan berisiko membuat Drive `C:` kehabisan ruang saat kompilasi/pengujian.
   - *Mitigasi:* Tempatkan folder `eduvia_backend/` dan `dokumentasi/` pada Drive `D:` (tersedia `234.67 GB`) atau kosongkan minimal 10–15 GB di Drive `C:` sebelum instalasi.
2. **Laravel Global Installer Belum Tersedia:**
   - Perintah `laravel new` belum bisa dijalankan langsung.
   - *Mitigasi:* Gunakan perintah resmi `composer create-project laravel/laravel:^10.0 eduvia_backend`.
3. **Postman Desktop Belum Terinstal:**
   - Pengujian endpoint REST API tidak bisa langsung memakai aplikasi desktop Postman sebelum diinstal.
   - *Mitigasi:* Instal Postman Desktop (disarankan di Drive `D:` atau setelah ruang `C:` lega), atau gunakan ekstensi VS Code (Thunder Client / REST Client) maupun Postman Web + Desktop Agent.
4. **PowerShell ExecutionPolicy Memblokir `npm.ps1`:**
   - Menjalankan `npm` di PowerShell memunculkan `PSSecurityException`.
   - *Mitigasi:* Gunakan `npm.cmd` / Command Prompt bila perlu mengompilasi aset Vite, atau gunakan aset statis AdminLTE di `public/` yang tidak bergantung pada build Vite saat runtime.
5. **Kompatibilitas MariaDB `10.4.32` dengan Migrasi Panjang String Laravel:**
   - MariaDB 10.4 dengan `utf8mb4` memiliki batas panjang key indeks `767` bytes pada konfigurasi tertentu (dapat memicu error `Specified key was too long` pada kolom `email` / `fcm_token` / `token` `255` karakter).
   - *Mitigasi:* Tambahkan `Schema::defaultStringLength(191);` pada `AppServiceProvider::boot()` dan sesuaikan panjang kolom indeks unik.
6. **Layanan MySQL/MariaDB & Apache Belum Berjalan + Koneksi Internet Saat Setup:**
   - XAMPP MariaDB harus dijalankan terlebih dahulu saat tahap pembuatan database dan migrasi, serta instalasi Composer membutuhkan akses internet yang stabil.
7. **Verifikasi Firebase ID Token & Pengiriman FCM dari Laravel:**
   - Memerlukan file *Service Account JSON* dari Firebase Console (jangan dimasukkan ke Git) dan paket PHP yang kompatibel dengan PHP 8.2 (seperti `kreait/firebase-php` atau Google OAuth2 HTTP v1 client).

---

## 9. Langkah Implementasi Berikutnya (Menunggu Persetujuan)

Setelah rencana pada dokumen ini disetujui, tahapan kerja yang disarankan:

1. **Konfirmasi Lokasi Direktori Kerja & Persiapan Ruang Disk:**
   - Menyepakati penempatan `eduvia_backend/` dan `dokumentasi/` (misalnya di `D:\EDUVIA_UAS\` atau sesuai preferensi lokasi yang memiliki ruang disk cukup) tanpa mengubah/memindahkan `flutter_app - pelajar/`.
2. **Tahap 03 — Inisialisasi Proyek Laravel 10.x & Database `eduvia_db`:**
   - Menyalakan Apache & MariaDB di XAMPP Control Panel.
   - Membuat database kosong `eduvia_db`.
   - Membuat proyek `eduvia_backend` via `composer create-project laravel/laravel:^10.0`, mengonfigurasi `.env`, `Schema::defaultStringLength(191)`, serta memasang Laravel Sanctum dan AdminLTE gratis.
3. **Tahap 04 — Migrasi Database, Seeder & Admin Dashboard (Blade + AdminLTE):**
   - Membuat seluruh migration, model Eloquent beserta relasinya, seeder data awal (kategori, 11 kursus dari desain EDUVIA, contoh lessons, akun admin), dan halaman CRUD AdminLTE.
4. **Tahap 05 — Implementasi & Pengujian REST API:**
   - Membangun seluruh controller API + `FormRequest`, lalu menguji seluruh endpoint (Auth, Profile, Courses, Cart, Checkout, My Courses, Notifications, Device Tokens).
5. **Tahap 06 — Integrasi Firebase (Auth + FCM) & Koneksi Flutter ke Backend:**
   - Menghubungkan Firebase Auth & FCM pada sisi Laravel dan `flutter_app - pelajar`, diikuti pengujian end-to-end (`flutter analyze`, `flutter test`, dan build/uji perangkat nyata).
