# STAGE 04 REPORT — DATABASE DESIGN & MIGRATION (EDUVIA)

**Tanggal:** 16 Desember 2026  
**Lokasi Desain Database:** `D:\EDUVIA_UAS\DATABASE_DESIGN.md`  
**Lokasi Laporan:** `D:\EDUVIA_UAS\STAGE_04_REPORT.md`  
**Lokasi Backend:** `D:\EDUVIA_UAS\eduvia_backend`  
**Status Stage 04:** Selesai & Terverifikasi

---

## 1. Hasil Audit Ulang Aplikasi Flutter

Pemeriksaan ulang dilakukan langsung terhadap folder aktif `C:\Users\LOQ\Documents\flutter_app - pelajar\lib` tanpa mengubah file Flutter apa pun:
- **File Aktif vs. File Legacy:**
  - Halaman aktif seluruhnya berada di `lib/screens/` (15 file), sedangkan `lib/screen/` (14 file) hanya berupa *barrel re-export*.
  - Model kursus aktif adalah `Course` (beserta `CartCourseItem`, `MyCourseItem`) di `lib/models/course_model.dart`, sedangkan `lib/core/dummy_data.dart` dan `lib/model/cart_item_model.dart` adalah file legacy tidak terpakai.
  - State in-memory dikelola oleh `lib/services/user_session.dart` (`UserModel`, `UserSession`) dan `lib/services/app_service.dart` (`AppService`).
- **Temuan Kebutuhan Data Aktual:**
  - `RegisterScreen` & `ProfileScreen`: membutuhkan `name` (`namaMahasiswa`), `nim`, `fakultas`, `jurusan`, `email`, `password`, preferensi `notification_enabled`, serta kesiapan `firebase_uid` & `role`.
  - `HomeScreen`, `ExploreCatalogScreen`, `CourseDetailScreen`: membutuhkan `categories` (`Programming`, `Design`, `Basis Data`, `Language`, `Lainnya`), `courses` (harga `DECIMAL`, rating, jumlah ulasan/siswa, thumbnail, status ketersediaan & populer), dan `lessons` (preview video & materi).
  - `CartScreen`, `CheckoutScreen`, `PaymentSuccessScreen`, `MyCoursesScreen`, `CourseVideosScreen`: membutuhkan `carts`, `cart_items`, `orders`, `order_items`, `payments` (5 metode: `bca`, `bsi`, `cod`, `qris`, `mandiri`), `enrollments`, dan `learning_progress`.
  - `NotificationScreen` & FCM: membutuhkan `notifications` dan `device_tokens`.

---

## 2. Daftar Fitur yang Dianalisis

1. Registrasi Mahasiswa (`RegisterScreen` — 7 input kapsul)
2. Login & Sesi Pengguna (`LoginScreen` + `UserSession`)
3. Profil Pengguna & Pengaturan (`ProfileScreen` — inisial avatar, nama, email, NIM, switch Notifikasi, ubah kata sandi, keluar)
4. Beranda & Katalog Kursus (`HomeScreen`, `ExploreCatalogScreen` — kategori, pencarian, kelas populer)
5. Detail Kursus & Preview Materi (`CourseDetailScreen`)
6. Keranjang Belanja (`CartScreen` + `AppService.cartItems`)
7. Checkout & Pembayaran (`CheckoutScreen` + `PaymentSuccessScreen`)
8. Kursus Saya & Video Pembelajaran (`MyCoursesScreen`, `CourseVideosScreen` + `AppService.myPurchasedCourses`)
9. Notifikasi (`NotificationScreen`)

---

## 3. Daftar Tabel yang Dirancang

Total terdapat **13 tabel domain Eduvia** di `eduvia_db` (1 tabel bawaan yang diperluas + 12 tabel baru), di samping tabel infrastruktur Laravel (`migrations`, `password_reset_tokens`, `sessions`, `cache`, `cache_locks`, `jobs`, `job_batches`, `failed_jobs`):

| No | Nama Tabel | Kelompok | Fungsi Utama |
|---|---|---|---|
| 1 | `users` *(diperluas)* | Pengguna | Akun mahasiswa & admin, identitas akademik (`nim`, `fakultas`, `jurusan`), `firebase_uid`, `role`, `notification_enabled`, `is_active` |
| 2 | `categories` | Pembelajaran | Kategori kursus (`Programming`, `Design`, `Basis Data`, `Language`, `Lainnya`) |
| 3 | `courses` | Pembelajaran | Data master kursus, harga `DECIMAL(12,2)`, rating, jumlah siswa/ulasan, status populer & ketersediaan, `SoftDeletes` |
| 4 | `lessons` | Pembelajaran | Daftar video/materi pembelajaran per kursus dengan urutan `order_index` dan `is_preview` |
| 5 | `enrollments` | Pembelajaran | Kepemilikan kursus oleh mahasiswa hasil pembelian, status, dan `progress_percent` |
| 6 | `learning_progress` | Pembelajaran | Pelacakan selesai & detik terakhir tontonan setiap `lesson` per `enrollment` |
| 7 | `carts` | Keranjang & Transaksi | Wadah keranjang aktif 1-per-user |
| 8 | `cart_items` | Keranjang & Transaksi | Item kursus dalam keranjang pengguna (unik per `cart_id` + `course_id`) |
| 9 | `orders` | Keranjang & Transaksi | Header pesanan (`order_code`, `total_amount` `DECIMAL`, `status`) |
| 10 | `order_items` | Keranjang & Transaksi | Snapshot item kursus & harga pada setiap pesanan |
| 11 | `payments` | Keranjang & Transaksi | Riwayat pembayaran pesanan (`payment_method`, `amount` `DECIMAL`, `status`, `paid_at`, `payload`) |
| 12 | `notifications` | Notifikasi | Riwayat notifikasi personal & broadcast untuk `NotificationScreen` |
| 13 | `device_tokens` | Notifikasi | Token FCM per perangkat mahasiswa untuk push notification |

> **Catatan Model Eloquent:** Dibuat/diperbarui 13 model Eloquent di `D:\EDUVIA_UAS\eduvia_backend\app\Models\`: `User`, `Category`, `Course`, `Lesson`, `Cart`, `CartItem`, `Order`, `OrderItem`, `Payment`, `Enrollment`, `LearningProgress`, `AppNotification`, dan `DeviceToken`.

---

## 4. Daftar Migration yang Dibuat

Seluruh migration dibuat baru secara berurutan tanpa mengubah migration bawaan Stage 03:

1. `2026_12_16_000001_add_eduvia_fields_to_users_table.php`
2. `2026_12_16_000002_create_categories_table.php`
3. `2026_12_16_000003_create_courses_table.php`
4. `2026_12_16_000004_create_lessons_table.php`
5. `2026_12_16_000005_create_carts_table.php`
6. `2026_12_16_000006_create_cart_items_table.php`
7. `2026_12_16_000007_create_orders_table.php`
8. `2026_12_16_000008_create_order_items_table.php`
9. `2026_12_16_000009_create_payments_table.php`
10. `2026_12_16_000010_create_enrollments_table.php`
11. `2026_12_16_000011_create_learning_progress_table.php`
12. `2026_12_16_000012_create_notifications_table.php`
13. `2026_12_16_000013_create_device_tokens_table.php`

---

## 5. Relasi Database

- `categories` (1) → (N) `courses` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
- `courses` (1) → (N) `lessons` (`ON UPDATE CASCADE`, `ON DELETE CASCADE`)
- `users` (1) → (0..1) `carts` (`ON UPDATE CASCADE`, `ON DELETE CASCADE`)
- `carts` (1) → (N) `cart_items` ← (1) `courses` (`ON UPDATE CASCADE`, `ON DELETE CASCADE`)
- `users` (1) → (N) `orders` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
- `orders` (1) → (N) `order_items` ← (1) `courses` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
- `orders` (1) → (N) `payments` ← (1) `users` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
- `users` (1) → (N) `enrollments` ← (1) `courses` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
- `orders` (1) → (0..N) `enrollments` (`ON UPDATE CASCADE`, `ON DELETE SET NULL`)
- `users` (1) → (N) `learning_progress` (`ON UPDATE CASCADE`, `ON DELETE CASCADE`)
- `enrollments` (1) → (N) `learning_progress` (`ON UPDATE CASCADE`, `ON DELETE CASCADE`)
- `lessons` (1) → (N) `learning_progress` (`ON UPDATE CASCADE`, `ON DELETE CASCADE`)
- `users` (1) → (N) `notifications` (`ON UPDATE CASCADE`, `ON DELETE CASCADE`)
- `users` (1) → (N) `device_tokens` (`ON UPDATE CASCADE`, `ON DELETE CASCADE`)

Seluruh nilai nominal uang (`courses.price`, `courses.original_price`, `orders.total_amount`, `order_items.price`, `payments.amount`) menggunakan tipe `DECIMAL(12,2)`.

---

## 6. Lokasi Backup Database

Sebelum migration baru dijalankan, backup database `eduvia_db` kondisi Stage 03 telah dibuat menggunakan `mysqldump.exe` dan disimpan aman di:
- **`D:\EDUVIA_UAS\database_backups\eduvia_db_pre_stage04_20261216_174335.sql`** (`9.285` bytes)

---

## 7. Hasil Migration

Perintah `php artisan migrate --no-interaction` berhasil menjalankan seluruh **13 migration baru (Batch 2)** tanpa error maupun warning:
- Batch `[1] Ran`: 3 migration bawaan Laravel (`0001_01_01_*`).
- Batch `[2] Ran`: seluruh 13 migration Eduvia (`2026_12_16_000001` s/d `2026_12_16_000013`).

---

## 8. Hasil Verifikasi Database

1. **Verifikasi Tabel (`SHOW TABLES`):** Seluruh **21 tabel** (13 tabel Eduvia + 8 tabel infrastruktur Laravel) tersedia di `eduvia_db`.
2. **Verifikasi Kolom (`SHOW COLUMNS FROM ...`):** Seluruh kolom, tipe data (`BIGINT UNSIGNED`, `DECIMAL(12,2)`, `VARCHAR`, `TEXT`, `TINYINT(1)`, `TIMESTAMP`, `LONGTEXT` untuk JSON di MariaDB 10.4), nullability, dan nilai default pada 13 tabel sesuai dengan `DATABASE_DESIGN.md`.
3. **Verifikasi Foreign Key & Aturan Relasi (`INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS`):** Seluruh **18 foreign key constraint** terpasang lengkap sesuai aturan `RESTRICT`, `CASCADE`, dan `SET NULL` yang dirancang.
4. **Verifikasi Index & Unique Constraint (`INFORMATION_SCHEMA.STATISTICS`):** Seluruh unique key (`users.firebase_uid`, `users.nim`, `users.email`, `categories.name`, `categories.slug`, `courses.slug`, `carts.user_id`, `cart_items(cart_id,course_id)`, `orders.order_code`, `order_items(order_id,course_id)`, `payments.payment_reference`, `enrollments(user_id,course_id)`, `learning_progress(user_id,lesson_id)`, `device_tokens.fcm_token`) dan index pencarian/filter terverifikasi aktif.
5. **Pengujian Otomatis Skema & Relasi Model (`tests/Feature/EduviaDatabaseSchemaTest.php`):**
   - Dijalankan dengan `php artisan test tests/Feature/EduviaDatabaseSchemaTest.php` menggunakan trait `DatabaseTransactions` (tidak meninggalkan data uji di database).
   - **Hasil:** **2 passed (27 assertions)** dalam `0.44s`; seluruh query relasi Eloquent antar 13 model teruji bekerja pada `eduvia_db` (`user_count = 0`, `course_count = 0`, `order_count = 0` setelah rollback otomatis).

---

## 9. Kendala yang Ditemukan

- **Tidak ada error migrasi maupun inkompatibilitas MariaDB 10.4.32.** Karena `innodb_default_row_format` pada MariaDB XAMPP bernilai `dynamic`, indeks unik pada `VARCHAR(255)` (`email`, `fcm_token`) berjalan mulus tanpa error `1071 Specified key was too long`.
- Pada MariaDB 10.4.32, tipe kolom `$table->json(...)` di Laravel (`payments.payload`, `notifications.data`) disimpan sebagai `longtext` di level engine MariaDB (perilaku standar MariaDB 10.4) dan tetap ter-cast sebagai `array` di Eloquent (`Payment`, `AppNotification`).

---

## 10. Hal yang Belum Dikerjakan (Sesuai Batasan Stage 04)

- Pembuatan Seeder data awal (5 kategori dan 11 kursus awal Eduvia + materi video) — belum diisi agar database bersih sebelum tahap API/Seeder.
- Pemasangan **Laravel Sanctum** (`php artisan install:api` untuk tabel `personal_access_tokens` & token auth).
- Pembangunan **REST API** (Auth, Profile, Courses, Cart, Checkout, My Courses, Progress, Notifications).
- Pembuatan **Dashboard Admin (Laravel Blade + AdminLTE)**.
- Integrasi **Firebase** (Authentication & FCM) dan modifikasi aplikasi **Flutter**.

---

## 11. Rekomendasi Stage 05

1. **Pemasangan Laravel Sanctum & Pembuatan Seeder Data Eduvia:**
   - Jalankan `php artisan install:api` (Laravel 12) untuk mengaktifkan `routes/api.php` dan migrasi `personal_access_tokens`, serta tambahkan `HasApiTokens` pada `App\Models\User`.
   - Buat `DatabaseSeeder` (Kategori, 11 Kursus sesuai Flutter, contoh 3 `lessons` per kursus, dan 1 akun admin awal).
2. **Pembangunan REST API Bertahap:**
   - Endpoint Autentikasi & Profil (`/api/auth/*`, `/api/profile/*`)
   - Endpoint Katalog & Materi (`/api/categories`, `/api/courses`, `/api/courses/{id}/lessons`)
   - Endpoint Keranjang, Order/Checkout & Kursus Saya (`/api/cart/*`, `/api/checkout`, `/api/my-courses`, `/api/learning-progress`)
   - Endpoint Notifikasi & Token Perangkat (`/api/notifications/*`, `/api/device-tokens`)
3. **Pengujian API:**
   - Siapkan koleksi pengujian API (HTTP test PHPUnit + dokumentasi endpoint untuk Postman/REST Client).
