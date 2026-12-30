# Dokumentasi Teknis Tugas UAS — EduVia Mitra Pengajar

Dokumen ini merangkum perancangan, implementasi, integrasi, keamanan, dan hasil pengujian aplikasi **EduVia - Platform Mitra Pengajar** (Frontend Flutter + Backend Laravel 13 + MariaDB + Firebase Authentication & FCM + Admin Dashboard AdminLTE v4).

---

## 1. Deskripsi Aplikasi

**EduVia Mitra Pengajar** adalah aplikasi mobile multi-fitur berbasis **Flutter** untuk pengajar/dosen dalam mengelola kelas, modul pembelajaran, jadwal mengajar, siswa terdaftar, tugas/kuis & penilaian, forum diskusi, pesan chat, dompet penghasilan, dan penarikan dana. Aplikasi terhubung secara full-stack ke backend **Laravel 13** yang menyediakan **79 endpoint REST API** serta **Admin Dashboard Web (AdminLTE 4)** pada database **MariaDB (`eduvia_pengajar_db`)**.

## 2. Tujuan Aplikasi

1. Mengubah aplikasi UI Flutter menjadi sistem full-stack nyata dengan persistensi basis data MariaDB/MySQL.
2. Menyediakan autentikasi aman menggunakan **Firebase Authentication** (Email/Password & Google Sign-In) dengan verifikasi ID Token di sisi server sebelum menerbitkan **Sanctum API Token**.
3. Menghadirkan komunikasi real-time satu arah berupa **Push Notification FCM** baik dari event pembelajaran/transaksi maupun broadcast Admin Dashboard.
4. Menyediakan panel web terpusat bagi Administrator untuk memantau statistik aktual, mengelola master data, menyetujui/menolak penarikan dana secara atomik, dan mengirim pengumuman.

## 3. Teknologi yang Digunakan

| Lapisan | Teknologi | Versi / Spesifikasi Terpasang |
|---|---|---|
| Frontend Mobile | Flutter & Dart | Dart `^3.13.5`, Android Package `id.eduvia.pengajar` |
| Autentikasi Klien | Firebase Auth & Google Sign-In | `firebase_core ^5.3.0`, `firebase_auth ^7.2.0`, `google_sign_in ^7.2.0` |
| Notifikasi Klien | FCM & Local Notifications | `firebase_messaging ^17.2.0`, `flutter_local_notifications ^23.2.0` |
| HTTP & Token Storage | Package `http` & `flutter_secure_storage` | `http ^1.7.0`, `flutter_secure_storage ^11.2.0` |
| Backend Framework | Laravel | **Laravel 13.48.0** (PHP `8.3.33`) |
| Database | MariaDB (XAMPP) | MariaDB `10.4.32`, database `eduvia_pengajar_db` |
| Verifikasi Firebase Server | Firebase Admin SDK Laravel | `kreait/laravel-firebase` (`FirebaseAuthService` & `FcmService`) |
| Keamanan API & RBAC | Laravel Sanctum & RoleMiddleware | Bearer Token + Middleware `role:admin,instructor` |
| Admin Dashboard | Laravel AdminLTE v4 (Bootstrap 5) | `jeroennoten/laravel-adminlte v4.1.0` (`almasaeed2010/adminlte v4.10.5`) |
| Pengujian API & Otomasi | Postman Collection v2.1 & PHPUnit | 79 endpoint terstruktur + 31 PHPUnit + 75 Flutter Test |

## 4. Arsitektur Sistem

```mermaid
flowchart LR
    Flutter["Aplikasi Flutter (pengajar_app)\n- FirebaseAuthService\n- FcmService & LocalNotifications\n- ApiClient (Sanctum Bearer)\n- AppState"]
    Firebase["Firebase Cloud\n- Authentication (Email/Google)\n- Cloud Messaging (FCM)"]
    LaravelAPI["Laravel 13 REST API\n(/api/* - 79 Endpoints)\n- Verify ID Token -> Sanctum\n- FormRequest & RoleMiddleware"]
    AdminWeb["Admin Dashboard Web\n(/admin/* - AdminLTE v4)\n- Session Auth (role:admin)\n- Approval Withdrawal & Broadcast"]
    MariaDB[("MariaDB 10.4.32\neduvia_pengajar_db\n(20 Tabel Domain)")]

    Flutter <-->|"1. Login Firebase / Terima FCM"| Firebase
    Flutter <-->|"2. Sync Token & REST JSON"| LaravelAPI
    LaravelAPI <-->|"3. Verify Token & Kirim Push"| Firebase
    LaravelAPI <-->|"4. Query / Mutasi Transaksional"| MariaDB
    AdminWeb <-->|"5. Manajemen Data & Saldo Atomik"| MariaDB
    AdminWeb -->|"6. Broadcast / Approval FCM"| Firebase
```

## 5. Struktur Database & 6. ERD

Basis data `eduvia_pengajar_db` memiliki **20 tabel domain** (`roles`, `users`, `fcm_tokens`, `course_categories`, `courses`, `course_modules`, `schedules`, `enrollments`, `assignments`, `questions`, `submissions`, `discussions`, `discussion_comments`, `messages`, `notifications`, `wallets`, `bank_accounts`, `transactions`, `payments`, `payment_logs`) serta 9 tabel sistem Laravel/Sanctum.

- Seluruh diagram relasi lengkap dan daftar Primary Key / Foreign Key terdokumentasi di [ERD_DATABASE.md](ERD_DATABASE.md).
- Mitigasi panjang indeks `utf8mb4` pada MariaDB 10.4 diterapkan di `backend_laravel/app/Providers/AppServiceProvider.php` (`Schema::defaultStringLength(191)`).

## 7. Integrasi Firebase Authentication

1. Pengguna melakukan registrasi/login (Email/Password atau Google Sign-In) melalui `FirebaseAuthService` di Flutter (`pengajar_app/lib/services/firebase_auth_service.dart`).
2. Flutter memperoleh **Firebase ID Token** lalu mengirimkannya ke `POST /api/auth/firebase`.
3. Backend [AuthController.php](file:///c:/ProjekFlutter/flutter_app_pengajar/backend_laravel/app/Http/Controllers/Api/AuthController.php) memverifikasi ID Token menggunakan **Firebase Admin SDK** (`kreait/laravel-firebase`) melalui `App\Services\FirebaseAuthService` (tidak mempercayai UID/email mentah dari klien).
4. Data pengguna disinkronkan ke tabel `users` beserta pembuatan `wallets` awal, lalu server menerbitkan **Sanctum Personal Access Token** yang disimpan aman pada `flutter_secure_storage` di perangkat.

## 8. Integrasi Firebase Push Notification (FCM)

- **Backend (`App\Services\FcmService`):**
  - Endpoint `POST /api/notifications/token` menyimpan token unik via hash SHA-256 ke tabel `fcm_tokens`.
  - Pengiriman multicast menggunakan `Messaging::sendMulticast()` pada channel Android `eduvia_high_importance` dan menonaktifkan otomatis token usang (`NotFound`/`InvalidTarget`), lalu tetap menyimpan histori ke tabel `notifications`.
  - Method `FcmService::safeSendToUser()` memastikan gangguan koneksi FCM tidak menggagalkan transaksi inti database (misalnya approval withdrawal atau penilaian tugas).
- **Frontend (`pengajar_app/lib/services/fcm_service.dart`):**
  - Meminta izin notifikasi Android 13+ (`POST_NOTIFICATIONS`), melakukan sinkronisasi token saat login/refresh (`onTokenRefresh`), dan menonaktifkan token saat logout.
  - Menangani 3 kondisi siklus hidup: **Foreground** (tampil sebagai banner via `flutter_local_notifications`), **Background** (`firebaseMessagingBackgroundHandler`), dan **Terminated** (`getInitialMessage` + navigasi ke route terverifikasi).

## 9. Implementasi REST API Laravel 13 (79 Endpoint)

Seluruh rute didefinisikan di [routes/api.php](file:///c:/ProjekFlutter/flutter_app_pengajar/backend_laravel/routes/api.php) dengan format respons standar (`success`, `message`, `data`, dan `meta` untuk pagination):

| Kelompok Modul | Jumlah Rute | Endpoint Utama | Autentikasi / Role |
|---|---|---|---|
| Health & Auth | 6 | `GET /api/health`, `POST /api/auth/firebase`, `GET /api/user`, `GET/PUT /api/auth/profile`, `POST /api/auth/logout` | Public (`health`, `firebase`) / Sanctum |
| Dashboard & Users | 4 | `GET /api/dashboard`, `GET /api/users`, `GET/PUT /api/users/{user}` | Sanctum (`instructor,admin` untuk dashboard) |
| Course Categories | 5 | `GET /api/categories`, `GET /api/categories/{id}`, `POST/PUT/DELETE /api/categories` | Sanctum (`admin` untuk CUD) |
| Courses & Modules | 10 | `GET/POST/PUT/PATCH/DELETE /api/courses`, `.../modules` | Sanctum (`instructor,admin` + kepemilikan) |
| Schedules | 6 | `GET/POST/PUT/PATCH/DELETE /api/schedules` | Sanctum (`instructor,admin` + kepemilikan) |
| Enrollments & Certificates | 7 | `GET/POST/PUT/PATCH /api/enrollments`, `GET /api/courses/{id}/enrollments`, `POST .../certificate` | Sanctum (`instructor,admin` untuk update/sertifikat) |
| Assignments, Questions & Submissions | 12 | `GET/POST/PUT/DELETE` tugas & soal, `POST .../submissions`, `POST/PATCH /api/submissions/{id}/grade` | Sanctum (siswa submit, pengajar grade) |
| Discussions & Comments | 8 | `GET/POST/DELETE` diskusi, `.../comments`, `.../like`, `PATCH .../solve` | Sanctum (`instructor,admin` untuk solve) |
| Messages / Chat | 5 | `GET /api/messages/conversations`, `GET/POST /api/messages`, `PATCH .../read`, `PATCH .../read-all` | Sanctum |
| Notifications & FCM | 6 | `GET /api/notifications`, `POST/DELETE /api/notifications/token`, `POST .../test-push`, `PATCH .../read`, `read-all` | Sanctum |
| Wallet, Bank Accounts & Transactions | 10 | `GET /api/wallet`, `POST /api/wallet/withdraw`, CRUD `/api/bank-accounts`, `GET /api/transactions` | Sanctum (`instructor,admin` untuk withdraw) |

## 10. Website Admin Dashboard (AdminLTE v4)

Panel web tersedia pada `/admin/*` (dan root `/` otomatis mengarahkan ke `/admin/login` atau `/admin/dashboard`):
- **Login & Proteksi Sesi:** [AdminAuthController.php](file:///c:/ProjekFlutter/flutter_app_pengajar/backend_laravel/app/Http/Controllers/Admin/AdminAuthController.php) menggunakan Laravel web guard dengan pemeriksaan ketat role `admin` (`auth` + `role:admin`).
- **Fitur Utama:**
  - `/admin/dashboard`: Statistik aktual real-time dari MariaDB + tabel transaksi & antrean penarikan terbaru.
  - `/admin/users`: Pencarian, filter role & status verifikasi, ubah role/status dengan proteksi anti self-demotion.
  - `/admin/categories`: CRUD lengkap kategori kursus.
  - `/admin/courses` & `/admin/schedules`: Filter, detail modul & siswa, ubah status (`active`/`published`, `draft`, `archived`), dan hapus data.
  - `/admin/transactions` & `/admin/withdrawals`: Riwayat seluruh transaksi serta aksi **Setujui** / **Tolak** penarikan dana (penolakan mengembalikan saldo ke `wallets.balance` via `DB::transaction` + `lockForUpdate` disertai notifikasi pengajar).
  - `/admin/notifications`: Broadcast notifikasi ke semua pengguna, per role, atau pengguna tertentu melalui `FcmService`.

## 11. Ruang Lingkup Layanan & Ekstensi Opsional

| Layanan | Status Saat Ini | Penjelasan Teknis |
|---|---|---|
| Firebase Auth & Google Sign-In | **Aktif & Terintegrasi** | Kredensial Android (`google-services.json`) & Service Account backend terpasang; login Email/Password, Google Sign-In, serta sinkronisasi token Sanctum berjalan penuh. |
| Firebase Cloud Messaging (FCM) | **Aktif & Terintegrasi** | Token perangkat terdaftar ke `fcm_tokens`; push multicast foreground/background dan broadcast melalui Admin Dashboard berfungsi penuh. |
| Layanan Opsional Lainnya *(Payment Gateway, Google Maps, Ekspedisi)* | **Di luar cakupan aktif (Skema Cadangan)** | Aplikasi **EduVia Mitra Pengajar** berfokus pada manajemen kelas, materi, jadwal, tugas/kuis, forum, chat, dan pencairan saldo pengajar melalui persetujuan Admin. Layanan pihak ketiga di luar kebutuhan utama pengajar tersebut tidak dipaksakan pada UI agar desain awal tetap konsisten, sementara struktur tabel pendukung (`payments`, `payment_logs`, kolom `latitude`/`longitude`) tetap disiapkan pada basis data bila kelak dikembangkan lebih lanjut. |

## 12. Pengujian Postman

File koleksi lengkap siap impor tersedia di:
- **Collection (79 Endpoint, 11 Folder):** [postman/EduVia_Pengajar_API.postman_collection.json](postman/EduVia_Pengajar_API.postman_collection.json)
- **Environment Lokal:** [postman/EduVia_Local.postman_environment.json](postman/EduVia_Local.postman_environment.json)

Cara penggunaan:
1. Import kedua file JSON ke aplikasi Postman.
2. Pilih environment **EduVia Local (Laravel 13 + MariaDB)** (`base_url = http://127.0.0.1:8000`).
3. Jalankan `POST /api/auth/firebase` (atau isi variable `sanctum_token` hasil autentikasi) lalu jalankan request di tiap folder untuk memverifikasi status kode (`200`/`201`) dan skema JSON respons.

## 13. Hasil Pengujian Keseluruhan

1. **Otomasi Backend (`php artisan test`):** **31 passed (315 assertions)** mencakup migrasi/seeding, autentikasi Firebase (verifier di-mock), FCM multicast & token deactivation (Messaging di-mock), CRUD seluruh REST API, proteksi role/kepemilikan, concurrency guard penarikan wallet, serta seluruh fitur Admin Dashboard.
2. **Analisis & Pengujian Flutter:** `flutter analyze` menghasilkan **0 issues**, `flutter test` lulus **75/75 test** (memakai mock `ApiClient`/HTTP), dan `flutter build apk --debug` berhasil menghasilkan `app-debug.apk`.
3. **Pengujian HTTP Live Server (`php artisan serve` + MariaDB `eduvia_pengajar_db`):**
   - Akses root `/` langsung diarahkan ke `/admin/login` (`200`), dan seluruh halaman Web Admin (`/admin/dashboard`, `/admin/users`, `/admin/categories`, `/admin/courses`, `/admin/schedules`, `/admin/transactions`, `/admin/withdrawals`, `/admin/notifications`) beserta aset AdminLTE CSS/JS/Logo terverifikasi mengembalikan HTTP **200**.
   - Pengujian live REST API (`/api/health`, `/api/auth/profile`, `/api/dashboard`, `/api/categories`, `/api/courses`, `/api/schedules`, `/api/enrollments`, `/api/discussions`, `/api/messages/conversations`, `/api/notifications`, `/api/wallet`, `/api/bank-accounts`, `/api/transactions`, serta pencabutan token via `POST /api/auth/logout` yang diikuti `401`) terverifikasi langsung pada MariaDB lokal.

## 14. Kesimpulan

Seluruh fondasi inti sistem full-stack **EduVia Mitra Pengajar**—meliputi aplikasi mobile Flutter (mempertahankan UI Figma asli), backend Laravel 13 dengan 79 endpoint REST API, database MariaDB dengan 20 tabel relasional, autentikasi Firebase & Google Sign-In, Firebase Cloud Messaging, serta Admin Dashboard berbasis AdminLTE v4—telah terintegrasi, terdokumentasi bersama ERD dan Postman Collection, serta lulus seluruh verifikasi regresi otomatis maupun smoke test server lokal.
