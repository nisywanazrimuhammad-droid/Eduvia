# EduVia — Platform Ekosistem Pendidikan Terpadu (Pengajar, Pelajar & Laravel 13)

Ekosistem aplikasi edukasi **EduVia** berbasis Flutter (`pengajar_app` dan `pelajar_app`) yang terintegrasi penuh pada satu backend terpadu **Laravel 13**, database **MariaDB/MySQL**, **Firebase Authentication & Cloud Messaging (FCM)**, **Jitsi Meet** (Kelas Live), **YouTube API** (Video Pembelajaran), **Midtrans Sandbox** (`QRIS`, `Virtual Account`, `E-Wallet`), **RajaOngkir** (Ongkos Kirim Modul Fisik), serta **Admin Dashboard AdminLTE v4 (Bootstrap 5)**.

---

## 1. Arsitektur Singkat Sistem

```text
+-----------------------------------+        REST JSON (Sanctum Bearer Token)
| Flutter Pengajar (pengajar_app)   | <--------------------------------------------+
| - Kelas, Modul YouTube & Preview  |                                              |
| - Jadwal & Kelas Live Jitsi Meet  |                                              v
| - Dompet & Penarikan Saldo        |                                +------------------------------+
+-----------------------------------+                                |     Backend Laravel 13       |
                                                                     |      (backend_laravel)       |
+-----------------------------------+        REST JSON /v1/*         | - API Pengajar (/api/*)      |
| Flutter Pelajar (pelajar_app)     | <----------------------------> | - API Pelajar (/api/v1/*)    |
| - Katalog, Cart, Midtrans Snap    |                                | - AdminLTE v4 (/admin/*)     |
| - In-App YouTube Player & Progres |                                +--------------+---------------+
| - Gabung Kelas Live Jitsi Meet    |                                               |
+-----------------------------------+                                               v
                                                                     +------------------------------+
                                                                     | MariaDB (eduvia_pengajar_db) |
                                                                     | 26 Migrations & Multi-Seeder |
                                                                     +------------------------------+
```

### Struktur Direktori Workspace

```text
flutter_app_pengajar/
├── backend_laravel/          # Backend Terpadu Laravel 13 (REST API /api/* + /api/v1/* + AdminLTE 4)
│   ├── app/Http/Controllers/
│   │   ├── Api/              # Endpoint Mitra Pengajar, Jitsi Meet & YouTube (/api/*)
│   │   ├── Api/V1/           # Endpoint Pelajar, Katalog, Cart, Order, Midtrans, Ongkir (/api/v1/*)
│   │   └── Admin/            # Controller Web Admin (/admin/*: Pengguna, Kursus, Jadwal, Order, Payout)
│   ├── app/Services/         # JitsiMeetService, YouTubeService, MidtransService, PaymentFulfillmentService
│   ├── storage/app/firebase/ # Private Service Account JSON (di-ignore Git)
│   ├── resources/views/admin/# Tampilan Blade AdminLTE v4 Bootstrap 5
│   └── tests/                # Unit & Feature Test PHPUnit (49 tests, 621+ assertions)
├── pengajar_app/             # Aplikasi Mitra Pengajar (id.eduvia.pengajar)
│   ├── lib/
│   │   ├── core/config/      # AppConfig (--dart-define API_BASE_URL)
│   │   ├── core/state/       # AppState terhubung ke REST API
│   │   └── services/         # ApiClient, FirebaseAuthService, FcmService, LiveClassLauncher, API Services
│   └── test/                 # Unit & Widget Tests (83 tests)
├── pelajar_app/              # Aplikasi Pelajar (com.eduvia.pelajar)
│   ├── lib/
│   │   ├── core/config/      # AppConfig (--dart-define API_BASE_URL)
│   │   ├── screens/          # Home, Katalog, Checkout Midtrans Snap, Video Player YouTube, Live Jitsi
│   │   └── services/         # ApiClient, AppService, StudentApiService, LiveClassLauncher
│   └── test/                 # Unit & Widget Tests (45 tests)
├── docs/                     # Dokumentasi Teknis UAS, ERD Database, & Postman Collection
└── README.md                 # Panduan instalasi, arsitektur, & pengujian End-to-End
```

---

## 2. Prasyarat Lingkungan

- **PHP** 8.3+ (`C:\laragon\bin\php\...`) & **Composer**
- **MariaDB / MySQL** (XAMPP / Laragon aktif di `127.0.0.1:3306`)
- **Flutter SDK** (`Dart ^3.13.5`) & **Android SDK / Emulator**
- **Konfigurasi Firebase** *(wajib ada secara lokal, jangan di-commit ke Git)*:
  - Backend: `backend_laravel/storage/app/firebase/firebase-credentials.json`
  - Flutter Android: `pengajar_app/android/app/google-services.json` (`applicationId: id.eduvia.pengajar`)

---

## 3. Instalasi & Menjalankan Backend Laravel 13

1. **Aktifkan MariaDB/MySQL** melalui panel XAMPP pada `127.0.0.1:3306` dan pastikan database `eduvia_pengajar_db` tersedia.

2. **Siapkan environment backend (`backend_laravel/.env`)**:
   - Salin dari `.env.example` bila belum ada:
     ```powershell
     cd c:\ProjekFlutter\flutter_app_pengajar\backend_laravel
     copy .env.example .env
     ```
   - Pastikan nilai inti sudah sesuai:
     ```env
     DB_CONNECTION=mariadb
     DB_HOST=127.0.0.1
     DB_PORT=3306
     DB_DATABASE=eduvia_pengajar_db
     DB_USERNAME=root
     DB_PASSWORD=

     FIREBASE_CREDENTIALS=storage/app/firebase/firebase-credentials.json
     FIREBASE_PROJECT_ID=eduvia-pengajar
     ADMIN_SEED_PASSWORD=EduviaAdmin2026!
     ```

3. **Install dependensi, migrasi, symlink storage, & seeding data awal**:
   ```powershell
   cd c:\ProjekFlutter\flutter_app_pengajar\backend_laravel
   composer install
   php artisan key:generate
   php artisan storage:link
   php artisan migrate --seed
   ```

4. **Jalankan server Laravel**:
   - **Untuk Emulator Android & Browser Lokal**:
     ```powershell
     cd c:\ProjekFlutter\flutter_app_pengajar\backend_laravel
     php artisan serve --host=127.0.0.1 --port=8000
     ```
   - **Untuk HP Fisik via Wi-Fi LAN** *(agar perangkat Android di Wi-Fi yang sama bisa mengakses)*:
     ```powershell
     cd c:\ProjekFlutter\flutter_app_pengajar\backend_laravel
     php artisan serve --host=0.0.0.0 --port=8000
     ```
     > Cek IPv4 Wi-Fi laptop Anda lewat `ipconfig` (contoh saat audit: `192.168.110.202`). Pastikan Windows Firewall mengizinkan port `8000` pada jaringan lokal (Private Wi-Fi).

5. **Login Admin Dashboard (Browser)**:
   - Buka: `http://127.0.0.1:8000/` atau `http://127.0.0.1:8000/admin/login` *(root `/` otomatis mengarahkan ke halaman Login Admin)*
   - **Email:** `admin@eduvia.id`
   - **Password:** `EduviaAdmin2026!` *(sesuai `ADMIN_SEED_PASSWORD` di `.env` lokal)*

6. **Dokumentasi Teknis, ERD, & Koleksi Postman**:
   - Dokumentasi UAS lengkap: [docs/DOKUMENTASI_UAS.md](docs/DOKUMENTASI_UAS.md)
   - ERD & relasi 20 tabel: [docs/ERD_DATABASE.md](docs/ERD_DATABASE.md)
   - Postman Collection (79 Endpoint): [docs/postman/EduVia_Pengajar_API.postman_collection.json](docs/postman/EduVia_Pengajar_API.postman_collection.json)
   - Postman Environment Lokal: [docs/postman/EduVia_Local.postman_environment.json](docs/postman/EduVia_Local.postman_environment.json)

---

## 4. Menjalankan Aplikasi Flutter (`pengajar_app` & `pelajar_app`)

1. **Install package Flutter**:
   ```powershell
   cd c:\ProjekFlutter\flutter_app_pengajar\pengajar_app; flutter pub get
   cd c:\ProjekFlutter\flutter_app_pengajar\pelajar_app; flutter pub get
   ```

2. **Jalankan di Emulator Android**:
   Pastikan emulator Android sudah menyala (`flutter emulators --launch flutter_emulator`), lalu `AppConfig.apiBaseUrl` otomatis mengarah ke `http://10.0.2.2:8000/api`:
   ```powershell
   flutter run -d emulator-5554
   ```

3. **Jalankan di HP Fisik Android via Wi-Fi Lokal**:
   Pastikan HP fisik dan laptop berada di jaringan Wi-Fi yang sama dan Laravel dijalankan dengan `--host=0.0.0.0 --port=8000`, lalu sertakan `--dart-define`:
   ```powershell
   cd c:\ProjekFlutter\flutter_app_pengajar\pengajar_app
   flutter run --dart-define=API_BASE_URL=http://<IP_LAPTOP>:8000/api
   ```
   Contoh:
   ```powershell
   flutter run --dart-define=API_BASE_URL=http://192.168.110.202:8000/api
   ```
   *(Build debug Android telah dilengkapi `src/debug/res/xml/network_security_config.xml` agar pengujian HTTP LAN berjalan lancar tanpa mengubah konfigurasi keamanan rilis.)*

---

## 5. Checklist Pengujian End-to-End Manual

Jalankan skenario berikut saat server Laravel aktif (`eduvia_pengajar_db`) untuk memverifikasi alur penuh dari HP/Emulator hingga Admin Dashboard:

### Skenario 1 — Autentikasi Firebase (Email/Password & Google Sign-In) & Sinkronisasi MySQL
- [ ] Buka aplikasi Flutter → pilih peran **Pengajar** → masuk ke halaman **Login / Register**.
- [ ] Daftar akun baru via **Email & Password** → verifikasi user baru tersimpan di Firebase Console dan muncul di **Admin Dashboard > Pengguna** (`role: instructor`, memiliki `firebase_uid`).
- [ ] Logout lalu uji **Login Email & Password** → pastikan token Sanctum tersimpan dan Dashboard langsung memuat data API.
- [ ] Uji **Masuk dengan Google (Google Sign-In)** → pilih akun Google → verifikasi sinkronisasi profil ke `/api/auth/firebase` dan halaman Dashboard terbuka tanpa perlu login ulang.
- [ ] Uji **Lupa Kata Sandi** dengan email terdaftar dan pastikan email reset Firebase terkirim.

### Skenario 2 — CRUD Kelas, Modul, & Jadwal Mengajar + Sinkronisasi Admin Panel
- [ ] Di Flutter (`Kursus Saya` / `Buat Kursus`), buat 1 kursus baru lengkap dengan judul, kategori, harga, deskripsi, dan status aktif.
- [ ] Tambahkan minimal 1 modul (PDF/Video) di dalam detail kursus tersebut, serta 1 jadwal mengajar pada menu **Jadwal**.
- [ ] Buka **Admin Dashboard > Kursus** dan **Jadwal Mengajar** → verifikasi kursus dan jadwal yang baru dibuat di Flutter tampil sesuai data MariaDB.
- [ ] Di **Admin Dashboard > Kursus**, ubah status kursus menjadi `Draft` lalu kembalikan ke `Aktif / Published`, kemudian refresh halaman **Kursus Saya** di Flutter untuk memastikan status tersinkronisasi.
- [ ] Uji hapus salah satu modul/jadwal test dari Flutter atau Admin Panel dan pastikan data hilang secara konsisten.

### Skenario 3 — Penarikan Dana di Flutter & Approval/Rejection di Admin Dashboard
- [ ] Pastikan akun pengajar memiliki saldo wallet > Rp 0 (atau gunakan akun/wallet uji di database) dan memiliki rekening tujuan pada menu **Dompet > Rekening Bank**.
- [ ] Di Flutter, ajukan penarikan dana (mis. Rp 100.000) → pastikan saldo dompet di Flutter langsung berkurang dan transaksi muncul berstatus `pending`.
- [ ] Buka **Admin Dashboard > Penarikan Dana**:
  - [ ] **Uji Setujui (Approve):** Klik **Setujui** pada transaksi pending → status berubah menjadi `Disetujui (Success)`, riwayat di Flutter ikut berubah menjadi `Success`, dan notifikasi persetujuan masuk.
  - [ ] **Uji Tolak (Reject):** Ajukan penarikan kedua di Flutter lalu klik **Tolak** di Admin Dashboard beserta alasan → verifikasi status menjadi `Ditolak (Rejected)` **dan saldo otomatis kembali** ke dompet pengajar di Flutter serta muncul notifikasi penolakan.

### Skenario 4 — Push Notification FCM (Foreground & Background)
- [ ] Pastikan pengguna sudah login di Flutter (sehingga `POST /api/notifications/token` telah mendaftarkan token ke tabel `fcm_tokens`) dan izin notifikasi Android 13+ telah diizinkan (`POST_NOTIFICATIONS`).
- [ ] Buka **Admin Dashboard > Push Notification**, pilih target pengguna yang sedang login (atau role `Pengajar`), isi judul & pesan, lalu klik **Simpan & Kirim Push Notification**:
  - [ ] **Kondisi Foreground** *(aplikasi terbuka)*: Banner notifikasi heads-up muncul via `eduvia_high_importance` dan badge/daftar pada tab **Notifikasi** di Flutter bertambah.
  - [ ] **Kondisi Background** *(tekan tombol Home di Android)*: Notifikasi muncul di system tray Android; saat notifikasi diklik, aplikasi terbuka dan menavigasi ke halaman terkait.

---

## 6. Verifikasi Otomatis Terakhir

| Komponen | Perintah | Hasil |
|---|---|---|
| Backend Laravel | `php artisan test` | 49 passed (621 assertions) |
| Pengajar Static Analysis | `flutter analyze` (`pengajar_app`) | 0 issues |
| Pengajar Unit & Widget Tests | `flutter test` (`pengajar_app`) | 83 passed |
| Pengajar Debug APK | `flutter build apk --debug` | Succeeded (`build/app/outputs/flutter-apk/app-debug.apk`) |
| Pelajar Static Analysis | `flutter analyze` (`pelajar_app`) | 0 issues |
| Pelajar Unit & Widget Tests | `flutter test` (`pelajar_app`) | 45 passed |
| Pelajar Debug APK | `flutter build apk --debug` | Succeeded (`build/app/outputs/flutter-apk/app-debug.apk`) |

## 7. Catatan Keamanan

- Jangan pernah menyimpan `.env` asli maupun `storage/app/firebase/firebase-credentials.json` ke Git atau ke dalam folder `pengajar_app`.
- Gunakan `.env.example` sebagai template variabel environment tanpa menyertakan kredensial rahasia.
- Seluruh endpoint terproteksi API mewajibkan header `Authorization: Bearer <sanctum_token>`, sementara seluruh endpoint Web Admin `/admin/*` mewajibkan sesi terautentikasi dengan role `admin`.
