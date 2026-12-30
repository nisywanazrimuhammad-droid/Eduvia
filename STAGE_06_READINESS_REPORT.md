# STAGE 06 — FIREBASE INTEGRATION READINESS AUDIT (`EDUVIA`)

**Tanggal Audit:** 17 Desember 2026  
**Proyek Flutter:** `C:\Users\LOQ\Documents\flutter_app - pelajar`  
**Proyek Backend:** `D:\EDUVIA_UAS\eduvia_backend`  
**Status:** Audit Kesiapan (Read-Only — belum ada pemasangan package, perubahan kode, perubahan migrasi, maupun modifikasi database).

---

## 1. Kondisi Proyek Flutter

### A. Versi SDK & Toolchain (`flutter doctor -v`)
- **Flutter SDK:** `3.47.9` (channel `stable`, lokasi: `C:\Users\LOQ\Documents\flutter`)
- **Dart SDK:** `3.13.7` (`pubspec.yaml` mensyaratkan `sdk: ^3.13.5`)
- **Android SDK:** `36.0.0` di `C:\Users\LOQ\AppData\Local\Android\sdk` (Emulator `37.2.12.0` tersedia)
- **Temuan Toolchain Penting (`flutter doctor -v`):**
  1. `flutter` dan `dart` belum terdaftar di `PATH` sistem (saat CLI harus dipanggil dengan path penuh atau ditambahkan ke `PATH`).
  2. **`cmdline-tools` component is missing** pada Android SDK dan **status lisensi Android belum diterima** (`flutter doctor --android-licenses`).
  3. **`java` tidak dikenali di `PATH`** dan `C:\Program Files\Android\Android Studio\jbr\bin\java.exe` tidak ditemukan (perlu memastikan lokasi JDK / Android Studio sebelum menjalankan build APK Gradle atau `keytool` untuk mengambil SHA-1).
  4. Debug keystore Android sudah ada di `%USERPROFILE%\.android\debug.keystore`.
  5. Ruang disk saat ini: Drive `C:` tersisa **`6.36 GB`**, Drive `D:` tersisa **`230.24 GB`**.

### B. Dependensi & Konfigurasi Proyek Flutter
- **`pubspec.yaml`:** Hanya memakai `flutter` (SDK), `cupertino_icons: ^1.0.8`, dan `flutter_lints: ^6.0.0`. Belum terdapat:
  - Plugin Firebase (`firebase_core`, `firebase_auth`, `firebase_messaging`, `google_sign_in`)
  - HTTP client (`http` / `dio`) dan penyimpanan token lokal (`flutter_secure_storage` / `shared_preferences`)
  - Plugin notifikasi lokal (`flutter_local_notifications`) jika ingin menampilkan head-up notification saat aplikasi di foreground.
- **Status Konfigurasi Firebase Sebelumnya:** **Belum pernah dikonfigurasi** (0%).
  - `android/app/google-services.json`: **Tidak ada**
  - `ios/Runner/GoogleService-Info.plist`: **Tidak ada**
  - `lib/firebase_options.dart`: **Tidak ada**
  - `Firebase.initializeApp()` di `lib/main.dart`: **Belum ada**

### C. Konfigurasi Android (`android/`)
- **`android/settings.gradle.kts`:**
  - Android Gradle Plugin (`com.android.application`): **`9.1.0`**
  - Kotlin Android Plugin (`org.jetbrains.kotlin.android`): **`2.4.0`**
  - Gradle Wrapper (`gradle-wrapper.properties`): **`9.3.1`**
  - Belum ada plugin `com.google.gms.google-services`.
- **`android/app/build.gradle.kts`:**
  - `namespace`: `"com.example.flutter_app"`
  - `applicationId`: `"com.example.flutter_app"` *(masih default template Flutter — perlu diputuskan apakah diubah sebelum didaftarkan di Firebase Console)*
  - `minSdk`: `flutter.minSdkVersion`, `compileSdk`: `flutter.compileSdkVersion`, `targetSdk`: `flutter.targetSdkVersion`
  - `JavaVersion.VERSION_17`, Kotlin `jvmTarget = JVM_17`
- **`android/app/src/main/AndroidManifest.xml`:**
  - **Belum memiliki** `<uses-permission android:name="android.permission.INTERNET"/>` (baru ada pada manifest `debug/` dan `profile/`).
  - **Belum memiliki** `<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>` (wajib untuk izin notifikasi FCM pada Android 13+ / API 33+).
  - `android:launchMode="singleTop"` sudah aktif (baik untuk penanganan click notifikasi FCM).

### D. Halaman Auth, Profil, Notifikasi & Sesi Pengguna
- **`lib/screens/login_screen.dart`:** Validasi lokal format email + panjang password ≥ 6, memanggil `UserSession.instance.login(...)` secara in-memory. Belum ada integrasi Firebase/API, belum ada tombol **Masuk dengan Google**, dan link `"Forgot Password?"` masih kosong (`onTap: () {}`).
- **`lib/screens/register_screen.dart`:** 7 input kapsul (`namaMahasiswa`, `nim`, `fakultas`, `jurusan`, `email`, `password`, `confirmPassword`), menyimpan ke `UserSession.instance.register(...)`.
- **`lib/screens/profile_screen.dart`:** Menampilkan inisial nama, nama, email, dan NIM dari `UserSession`; memiliki switch `"Notifikasi"` lokal (`_isNotificationEnabled`), dialog `"Perbarui kata sandi"` (hanya ubah state memori lalu `logout`), dan tombol `"Keluar"`.
- **`lib/screens/notification_screen.dart`:** Masih menampilkan empty state statis.
- **`lib/services/user_session.dart`:** Singleton `ChangeNotifier` in-memory tanpa token Sanctum, tanpa `firebase_uid`, dan tanpa penyimpanan persisten.
- **Catatan Test Flutter:** `test/widget_test.dart` memiliki **35 widget test** yang menguji halaman tanpa inisialisasi Firebase/network asli — seluruh integrasi nantinya harus memakai abstraksi/service yang dapat di-mock agar tidak merusak test existing.

---

## 2. Kondisi Backend Laravel (`D:\EDUVIA_UAS\eduvia_backend`)

- **Framework & Dependensi (`composer.json`):**
  - `Laravel 12.77.0`, `PHP 8.2.12`, `laravel/sanctum: v4.5.0`, `guzzlehttp/guzzle: 7.19.0`.
  - Belum ada package verifikasi Firebase (`kreait/firebase-php` atau `firebase/php-jwt`).
- **Database `users` (`eduvia_db`):**
  - Sudah sangat siap untuk Firebase: memiliki kolom `firebase_uid` (`varchar(128)`, nullable, unique), `nim` (nullable, unique), `fakultas` (nullable), `jurusan` (nullable), `email` (unique), `password` (**nullable**, mendukung akun Google Sign-In tanpa password lokal), `role` (`student`/`admin`), `notification_enabled` (`boolean`), `is_active` (`boolean`).
- **Tabel Notifikasi & Token Perangkat:**
  - Tabel `notifications` dan `device_tokens` (`user_id`, `fcm_token` unique, `platform`, `device_name`, `is_active`, `last_used_at`) sudah ada bersama model `AppNotification` dan `DeviceToken`.
- **Middleware & Proteksi API:**
  - `auth:sanctum` + middleware `active` (`EnsureUserIsActive`) + middleware `role` (`EnsureRole`) sudah tersedia dan teruji.
  - Akun dengan `is_active = false` otomatis ditolak dengan `403 Forbidden`.
- **Kekurangan Backend Saat Ini untuk Firebase:**
  1. Belum ada endpoint pertukaran/verifikasi Firebase ID Token (mis. `POST /api/v1/auth/firebase`).
  2. Belum ada endpoint sinkronisasi profil / update preferensi notifikasi (`PUT /api/v1/profile`, `PATCH /api/v1/profile/notifications`).
  3. Belum ada endpoint manajemen `device_tokens` (`POST /api/v1/device-tokens`, `DELETE /api/v1/device-tokens`) untuk menyimpan/menonaktifkan token FCM.
  4. Belum ada `FcmService` (pengiriman FCM HTTP v1 API) maupun konfigurasi `config/services.php` / `.env` untuk path file Service Account JSON Firebase.
  5. **`.gitignore` Laravel** belum memiliki aturan khusus untuk mengabaikan file Service Account JSON (mis. `/storage/app/firebase/` atau `*-firebase-adminsdk-*.json`).

---

## 3. Kebutuhan Konfigurasi Firebase

Untuk mengaktifkan seluruh komponen yang direncanakan, diperlukan:

1. **Firebase Project** di Firebase Console.
2. **Aplikasi Android** terdaftar pada project tersebut dengan `applicationId` yang persis sama dengan `android/app/build.gradle.kts` (disarankan menetapkan package name final terlebih dahulu, misal `com.eduvia.pelajar`, atau tetap memakai `com.example.flutter_app` jika memang diinginkan).
3. **File `google-services.json`** diunduh dari Firebase Console dan diletakkan di `android/app/google-services.json` (berisi API key client publik, project ID, dan app ID — **bukan** private key admin).
4. **Sertifikat SHA-1 & SHA-256** dari keystore debug (dan release jika membangun APK release) didaftarkan di **Project Settings → Your apps (Android) → Add fingerprint** agar **Google Sign-In** berfungsi di Android.
5. **Authentication Providers** diaktifkan:
   - **Email/Password**
   - **Google** (dengan Support Email project diisi)
6. **Cloud Messaging (FCM API v1)** aktif (aktif secara default pada project Firebase modern; gunakan **FCM HTTP v1 API**, bukan Legacy Server Key yang sudah dihentikan Google).
7. **Firebase Admin SDK Service Account JSON** (diunduh dari **Project Settings → Service accounts → Generate new private key**) disimpan **HANYA di sisi server Laravel** (mis. `D:\EDUVIA_UAS\eduvia_backend\storage\app\firebase\service-account.json`, ter-exclude di `.gitignore`), **TIDAK PERNAH** disimpan di proyek Flutter.
8. **Konfigurasi CORS & Network Security (untuk pengujian Flutter ke Laravel lokal):**
   - Pastikan emulator Android mengakses backend melalui `http://10.0.2.2:8000/api/v1` (atau IP LAN untuk HP fisik), dan `AndroidManifest.xml` dikonfigurasi dengan izin `INTERNET` (serta `network_security_config` cleartext hanya untuk host lokal/dev jika pakai HTTP non-HTTPS).

---

## 4. Potensi Konflik Versi atau Dependensi

1. **Toolchain Android Sangat Baru (`AGP 9.1.0` + `Gradle 9.3.1` + `Kotlin 2.4.0`):**
   - Sebagian versi lama `com.google.gms.google-services` atau plugin FlutterFire yang belum diuji pada AGP 9.x / Kotlin 2.4 berisiko gagal saat Gradle sync/compile.
   - *Mitigasi:* Gunakan versi terbaru dan stabil dari `firebase_core`, `firebase_auth`, `firebase_messaging`, `google_sign_in`, dan plugin `com.google.gms:google-services` (`4.4.x+`), serta segera jalankan uji build APK setelah instalasi plugin.
2. **Komponen Android SDK & JDK Belum Lengkap di CLI (`cmdline-tools` missing & `java` tidak di PATH):**
   - Saat ini `flutter build apk` lewat terminal akan gagal sebelum `cmdline-tools`, lisensi Android SDK, dan JDK (`JAVA_HOME`) disiapkan.
3. **Perubahan Breaking API pada `google_sign_in` v7.x vs v6.x:**
   - Versi terbaru `google_sign_in` (`7.x`) memiliki perubahan API inisialisasi (`GoogleSignIn.instance.initialize(...)`) dibanding `6.x` (`GoogleSignIn()`). Pemilihan versi harus konsisten dengan `firebase_auth`.
4. **`minSdkVersion` Android:**
   - Plugin `firebase_core` / `firebase_auth` modern umumnya mensyaratkan `minSdk >= 23` (sedangkan template Flutter memakai `flutter.minSdkVersion`, biasanya 21 atau 23/24 tergantung versi Flutter). Pastikan `minSdk` kompatibel saat pemasangan.
5. **Kompatibilitas Paket Firebase di Laravel 12 (`PHP 8.2.12`):**
   - Saat memasang `kreait/firebase-php` (atau `kreait/laravel-firebase`) maupun `firebase/php-jwt`, pastikan versi paket yang dipilih mendukung `Laravel 12` (`illuminate/support: ^12.0`). Paket `kreait/firebase-php` murni (`^7.x`) tidak terikat versi `illuminate/*` dan kompatibel dengan PHP 8.2 + `guzzlehttp/guzzle ^7.0`.

---

## 5. Rancangan Alur Autentikasi: Flutter → Firebase → Laravel

**Prinsip Utama Keamanan:**  
- **Firebase ID Token ≠ Sanctum Token.**  
- Laravel **TIDAK PERNAH** mempercayai `firebase_uid` atau `email` mentah dari request JSON Flutter tanpa memverifikasi tanda tangan kriptografis **Firebase ID Token (JWT)** di backend.

```text
[Flutter App]                     [Firebase Auth]                  [Laravel API (/api/v1)]               [MariaDB eduvia_db]
      |                                  |                                    |                                |
      |-- 1. SignIn / SignUp / Google -->|                                    |                                |
      |<-- 2. Firebase User + ID Token --|                                    |                                |
      |                                                                       |                                |
      |-- 3. POST /api/v1/auth/firebase ------------------------------------->|                                |
      |      { id_token, name?, nim?, fakultas?, jurusan? }                   |-- 4. Verifikasi JWT & aud/iss  |
      |                                                                       |      (ekstrak uid & email)     |
      |                                                                       |-- 5. Cari/Buat/Update User --->|
      |                                                                       |<-- 6. Cek is_active == true ---|
      |                                                                       |      (jika false -> 403)       |
      |                                                                       |-- 7. Terbitkan Sanctum Token ->|
      |<-- 8. { sanctum_token, user } ----------------------------------------|                                |
      |                                                                       |                                |
      |-- 9. Request API /cart, /orders, /my-courses ------------------------>|                                |
      |      Header: Authorization: Bearer <sanctum_token>                    |-- 10. Guard auth:sanctum ----->|
```

### Rincian Sinkronisasi Akun (`users`):
1. **Pencocokan Akun:** Backend mengekstrak `uid` (`sub`), `email`, `email_verified`, dan `name` dari hasil verifikasi Firebase ID Token.
2. **Lookup Urutan Aman:**
   - Cari user berdasarkan `firebase_uid = uid`.
   - Jika belum ada dan `email` tersedia & `email_verified` valid (atau akun email/password), cari berdasarkan `email`; jika ketemu, tautkan `firebase_uid = uid` ke record tersebut.
   - Jika belum ada sama sekali: buat record `users` baru (`role = 'student'`, `is_active = true`, `notification_enabled = true`, `password = null`). Data akademik (`nim`, `fakultas`, `jurusan`) diisi dari payload registrasi jika dikirim dan belum terisi (dengan validasi `nim` unik agar tidak bentrok `422`).
3. **Pemeriksaan Status Aktif:** Jika `$user->is_active === false`, backend **menolak penerbitan token Sanctum** (`403 Forbidden`) dan tidak mengizinkan akses API.
4. **Manajemen Password (`ProfileScreen`):** Untuk akun Email/Password Firebase, perubahan kata sandi dilakukan lewat Firebase Auth di Flutter (re-autentikasi sandi lama + `updatePassword`), sedangkan akun Google Sign-In tidak memakai form ubah password lokal.
5. **Logout:** Flutter memanggil `POST /api/v1/auth/logout` (mencabut Sanctum token & menonaktifkan `fcm_token` perangkat), lalu memanggil `FirebaseAuth.instance.signOut()` (dan `GoogleSignIn.signOut()` jika login Google).

---

## 6. Rancangan Firebase Cloud Messaging (FCM)

1. **Pendaftaran Token Perangkat (Flutter → Laravel):**
   - Setelah login sukses dan memperoleh Sanctum token, Flutter meminta izin notifikasi (`FirebaseMessaging.instance.requestPermission()` — memicu dialog izin Android 13+ karena `POST_NOTIFICATIONS`).
   - Flutter mengambil token via `FirebaseMessaging.instance.getToken()` dan memantau `onTokenRefresh`.
   - Flutter mengirim token ke endpoint baru: **`POST /api/v1/device-tokens`** (`{ fcm_token, platform: 'android', device_name }`) → disimpan/di-upsert ke tabel `device_tokens` milik user aktif (`last_used_at = now()`, `is_active = true`).
   - Saat user mematikan switch `"Notifikasi"` di `ProfileScreen` (`PATCH /api/v1/profile/notifications` → `users.notification_enabled = false`) atau melakukan logout (`DELETE /api/v1/device-tokens`), server menghormati preferensi tersebut sebelum mengirim push notification.
2. **Pengiriman Notifikasi (Laravel → FCM HTTP v1 API):**
   - `FcmService` di Laravel menggunakan **Service Account JSON** (OAuth 2.0 scope `firebase.messaging`) untuk mengirim pesan ke `https://fcm.googleapis.com/v1/projects/{project_id}/messages:send`.
   - Setiap notifikasi yang dikirim ke user (mis. konfirmasi order/pembayaran, kursus baru, atau broadcast admin) juga disimpan ke tabel **`notifications`** agar dapat dibaca pada `NotificationScreen` lewat `GET /api/v1/notifications`.
3. **Penanganan di Flutter (3 State):**
   - **Foreground:** `FirebaseMessaging.onMessage` (tampilkan banner/snackbar atau `flutter_local_notifications` + refresh daftar notifikasi).
   - **Background:** Top-level `@pragma('vm:entry-point')` handler untuk `FirebaseMessaging.onBackgroundMessage`.
   - **Terminated / Tap Notifikasi:** `getInitialMessage()` & `onMessageOpenedApp` untuk mengarahkan pengguna ke `NotificationScreen` atau halaman terkait.

---

## 7. Daftar Tindakan yang Perlu Anda Lakukan (Pemilik Proyek)

Sebelum tahap implementasi Firebase dimulai, berikut daftar tindakan yang perlu Anda siapkan:

1. **Konfirmasi Identitas Package Android (`applicationId`):**
   - Putuskan apakah tetap memakai `com.example.flutter_app` atau mengubah ke ID unik (mis. `com.eduvia.pelajar`) sebelum mendaftarkan app di Firebase Console.
2. **Konfigurasi di Firebase Console (https://console.firebase.google.com/):**
   - Buat project Firebase baru (mis. `Eduvia`) atau pilih project yang sudah ada.
   - Tambahkan aplikasi **Android** dengan `applicationId` yang disepakati.
   - Daftarkan **SHA-1** (dan **SHA-256**) dari keystore debug Anda (`%USERPROFILE%\.android\debug.keystore`) agar Google Sign-In dapat berjalan.
   - Unduh **`google-services.json`** (nantinya ditempatkan di `android/app/google-services.json`).
   - Aktifkan **Authentication → Sign-in method**: **Email/Password** dan **Google** (isi support email).
   - Pastikan **Cloud Messaging API (V1)** aktif di **Project Settings → Cloud Messaging**.
   - Buka **Project Settings → Service accounts → Generate new private key**, unduh file **Service Account JSON** (simpan aman; nantinya diletakkan hanya di backend `D:\EDUVIA_UAS\eduvia_backend\storage\app\firebase\`).
3. **Persiapan Android Build Toolchain di PC Anda (jika akan build/run ke HP atau emulator Android):**
   - Pastikan **Android Studio / JDK** terpasang dan `JAVA_HOME` / `cmdline-tools` SDK tersedia, lalu jalankan `flutter doctor --android-licenses` agar `flutter build apk` / `flutter run` dapat berjalan mulus.

---

## 8. Urutan Implementasi yang Direkomendasikan (Setelah Disetujui)

1. **Langkah 1 — Finalisasi `applicationId` & Prasyarat Android:** Tetapkan `applicationId`, tambahkan `INTERNET` + `POST_NOTIFICATIONS` di `AndroidManifest.xml`, serta verifikasi `cmdline-tools`/JDK.
2. **Langkah 2 — Setup Firebase Console & Credential Aman:** Tempatkan `google-services.json` di Flutter dan Service Account JSON di `storage/app/firebase/` Laravel (ter-exclude di `.gitignore`).
3. **Langkah 3 — Backend Laravel (Firebase Token Exchange & Device Tokens):**
   - Pasang `kreait/firebase-php` (atau verifier JWT Google) di `eduvia_backend`.
   - Buat `FirebaseAuthService`, `FcmService`, endpoint `POST /api/v1/auth/firebase`, `PATCH /api/v1/profile/notifications`, `POST /api/v1/device-tokens`, `DELETE /api/v1/device-tokens`, dan uji penuh dengan PHPUnit terisolasi.
4. **Langkah 4 — Flutter Firebase Core & Build Verification:**
   - Pasang `firebase_core`, `firebase_auth`, `google_sign_in`, `firebase_messaging`, dan `http`/`dio` + `flutter_secure_storage`, lalu langsung uji kompilasi Android (`flutter build apk --debug`) untuk memastikan tidak ada konflik dengan AGP `9.1.0` / Kotlin `2.4.0`.
5. **Langkah 5 — Integrasi Auth, Profil, Katalog, Keranjang, Order & FCM di Flutter:**
   - Hubungkan `LoginScreen`, `RegisterScreen`, `ProfileScreen`, `HomeScreen`, `ExploreCatalogScreen`, `CartScreen`, `CheckoutScreen`, `MyCoursesScreen`, dan `NotificationScreen` ke REST API + Firebase secara bertahap sambil menjaga `flutter analyze` dan `flutter test` tetap lulus.

---

## 9. Risiko dan Solusi

| No | Risiko | Dampak | Solusi / Mitigasi |
|---|---|---|---|
| 1 | **Konflik AGP `9.1.0` / Kotlin `2.4.0` dengan Plugin Firebase / Google Services** | Build Android Gradle gagal | Uji `flutter build apk --debug` segera setelah menambah `firebase_core` + `google-services` sebelum mengubah UI Flutter. |
| 2 | **`cmdline-tools` hilang & `java` tidak di `PATH`** | Tidak bisa build APK / mengambil SHA-1 via CLI | Instal Android SDK Command-line Tools via Android Studio SDK Manager, terima lisensi SDK, dan gunakan JDK Android Studio (`keytool`). |
| 3 | **Lupa mendaftarkan SHA-1 debug/release di Firebase Console** | Google Sign-In gagal (`ApiException: 10`) | Ambil SHA-1 dari `debug.keystore` dan daftarkan di Firebase Console sebelum uji Google Sign-In. |
| 4 | **Kebocoran Service Account JSON / Credential ke Git atau Flutter** | Pengambilalihan akses penuh Firebase project | Simpan Service Account JSON hanya di `storage/app/firebase/` Laravel dan daftarkan ke `.gitignore`. |
| 5 | **User login Google Sign-In belum punya `nim`, `fakultas`, `jurusan`** | Data mahasiswa di `ProfileScreen` masih kosong (`-`) | Buat kolom akademik nullable di `users` (sudah siap!) dan arahkan user melengkapi profil akademik jika kosong, atau isi lewat dialog/form lengkapi profil. |
| 6 | **35 Widget Test Flutter gagal jika `Firebase.initializeApp()` dipanggil keras** | Regresi test suite Flutter | Bungkus pemanggilan Firebase & API dalam service yang bisa di-inject/mock pada test. |
| 7 | **Menukar `uid` mentah tanpa verifikasi ID Token di Laravel** | Celah keamanan impersonasi akun (*account takeover*) | Backend wajib memverifikasi `id_token` dengan kunci publik Google / Firebase Admin SDK dan mengambil `uid` + `email` hanya dari klaim token terverifikasi. |
