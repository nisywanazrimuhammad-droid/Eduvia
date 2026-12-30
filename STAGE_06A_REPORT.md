# STAGE 06A REPORT — FINALISASI IDENTITAS ANDROID & PERSIAPAN BUILD ENVIRONMENT (`EDUVIA`)

**Tanggal:** 18 Desember 2026  
**Proyek Flutter:** `C:\Users\LOQ\Documents\flutter_app - pelajar`  
**Lokasi Laporan:** `D:\EDUVIA_UAS\STAGE_06A_REPORT.md`  
**Status Stage 06A:** Perubahan `applicationId`, konfigurasi JBR, `flutter analyze`, dan seluruh `35/35` widget test **BERHASIL**; build APK debug **GAGAL** akibat ruang disk Drive `C:` habis saat proses kompilasi Gradle (`There is not enough space on the disk`).

---

## 1. Lokasi & Ukuran Backup Proyek

Backup dibuat lengkap **sebelum** perubahan dilakukan (mengecualikan cache/build besar `.dart_tool`, `build`, `.gradle`, `.kotlin`, `.idea`):
- **Lokasi Backup Proyek Flutter:** `D:\EDUVIA_UAS\backups\flutter_app_pelajar_stage06a_20261218`
- **Jumlah File & Ukuran:** `210` file, **`1.3 MB`** (mencakup seluruh `lib/`, `android/`, `ios/`, `assets/`, `test/`, `pubspec.yaml`, `pubspec.lock`).
- **Backup APK Lama:** `D:\EDUVIA_UAS\builds\eduvia_pre_stage06a_old_debug.apk` (`79.000.964` bytes, bertanggal `12/16/2026 5:35:11 PM`).

---

## 2. Perubahan `applicationId` & Konfigurasi Android

- **Sebelum:** `com.example.flutter_app`
- **Sesudah:** `com.eduvia.pelajar`

### Daftar File yang Diubah / Dipindahkan
1. `C:\Users\LOQ\Documents\flutter_app - pelajar\android\app\build.gradle.kts`
   - Mengubah `namespace = "com.example.flutter_app"` → `namespace = "com.eduvia.pelajar"`
   - Mengubah `applicationId = "com.example.flutter_app"` → `applicationId = "com.eduvia.pelajar"`
2. `C:\Users\LOQ\Documents\flutter_app - pelajar\android\app\src\main\kotlin\com\eduvia\pelajar\MainActivity.kt` *(baru)*
   - Mengubah `package com.example.flutter_app` → `package com.eduvia.pelajar` agar selaras dengan `android:name=".MainActivity"` di `AndroidManifest.xml`.
3. `C:\Users\LOQ\Documents\flutter_app - pelajar\android\app\src\main\kotlin\com\example\flutter_app\MainActivity.kt` *(dihapus folder package lamanya setelah pemindahan agar tidak terjadi duplikasi kelas `MainActivity`)*.
4. Konfigurasi lokal Flutter CLI (`flutter config`):
   - `android-studio-dir`: `C:\Program Files\Android\Android Studio2`
   - `jdk-dir`: `C:\Program Files\Android\Android Studio2\jbr`

---

## 3. Versi Perangkat Lunak & Kondisi Android SDK

| Komponen | Versi / Detail Terukur |
|---|---|
| **Flutter SDK** | `3.47.9` (channel `stable`) di `C:\Users\LOQ\Documents\flutter` |
| **Dart SDK** | `3.13.7` |
| **Java / JBR (Android Studio 2)** | `openjdk version "25.0.3" 2026-04-21` (`C:\Program Files\Android\Android Studio2\jbr\bin\java.exe`) — **tanpa instalasi JDK baru** |
| **Gradle Wrapper** | `9.3.1` (`android/gradle/wrapper/gradle-wrapper.properties`) |
| **Android Gradle Plugin (AGP)** | `9.1.0` (`android/settings.gradle.kts`) |
| **Kotlin Android Plugin** | `2.4.0` (`android/settings.gradle.kts`) |
| **Android SDK Location** | `C:\Users\LOQ\AppData\Local\Android\sdk` |
| **Android SDK Platforms** | `android-35`, `android-36`, `android-37.0` |
| **Android Build Tools** | `36.0.0` |
| **Android Emulator** | `37.2.12.0` |
| **Android Command-line Tools (`cmdline-tools`)** | **Tidak tersedia** di `C:\Users\LOQ\AppData\Local\Android\sdk\cmdline-tools` |
| **Android SDK License** | File `licenses/android-sdk-license` ada, namun status lisensi di `flutter doctor` masih `unknown` karena `cmdline-tools` (`sdkmanager`) belum terpasang |

---

## 4. Hasil Verifikasi

1. **`flutter doctor -v`:**
   - Flutter `3.47.9` (peringatan `flutter` & `dart` belum di `PATH`), Windows 11, Chrome, dan Network Resources berstatus OK.
   - Android toolchain terdeteksi di SDK `36.0.0`, namun masih menampilkan `[!]`: `cmdline-tools component is missing` dan `Android license status unknown` (karena `cmdline-tools` belum terpasang di Android Studio SDK Manager).
2. **`flutter analyze`:**
   - **Lulus:** `No issues found! (ran in 6.5s)` — 0 error, 0 warning.
3. **Automated Tests (`flutter test`):**
   - **Lulus:** **`35/35` tests passed (`All tests passed!`)** dalam `12s`, tidak ada regresi pada fitur lama.
4. **Build APK Debug (`flutter build apk --debug`):**
   - **Gagal** pada tahap akhir Gradle (`:app:dexBuilderDebug` dan `:app:mergeDebugNativeLibs`) setelah `4m 42s`.
   - **Lokasi APK Baru:** Belum terbentuk karena build gagal.
   - **Catatan Positif dari Log Build:** Gradle `9.3.1` + AGP `9.1.0` + JBR `25.0.3` berhasil memvalidasi perubahan `com.eduvia.pelajar` dan mengompilasi `MainActivity` (`MainActivity.dex`), membuktikan struktur package Kotlin & `build.gradle.kts` valid.

---

## 5. Konfirmasi Keamanan & Integritas Proyek

- **APK Lama Tidak Ditimpa:**
  - `C:\Users\LOQ\Documents\flutter_app - pelajar\build\app\outputs\flutter-apk\app-debug.apk` (`79.000.964` bytes, `12/16/2026 5:35:11 PM`) tetap utuh.
  - Salinan cadangan APK lama juga diamankan di `D:\EDUVIA_UAS\builds\eduvia_pre_stage06a_old_debug.apk` (`79.000.964` bytes).
- **Backend Laravel & Database Tidak Diubah:** Tidak ada file di `D:\EDUVIA_UAS\eduvia_backend` maupun tabel/data di `eduvia_db` yang diubah.
- **UI & Fitur Flutter Tidak Diubah:** Tidak ada perubahan desain, warna, font, navigasi, aset, maupun kode fitur di `lib/`.
- **Firebase Belum Dipasang:** Tidak ada paket Firebase maupun `google-services.json` yang ditambahkan pada Stage 06A.

---

## 6. Masalah yang Ditemukan & Rekomendasi Solusi

### Masalah 1 — Kegagalan Build APK Karena Disk Drive `C:` Penuh (`There is not enough space on the disk`)
- **Penyebab:** Saat Gradle `assembleDebug` berjalan, seluruh cache Gradle (`C:\Users\LOQ\.gradle`) dan folder output `build/` proyek berada di Drive `C:`, yang sebelumnya hanya memiliki ruang bebas terbatas (~`6.36 GB`) dan turun menjadi **`1.55 GB`** saat task `:app:dexBuilderDebug` & `:app:mergeDebugNativeLibs` menulis file intermediate. Sementara itu Drive `D:` memiliki **`229.91 GB`** ruang bebas.
- **Rekomendasi Solusi (Tanpa Upgrade Massal):**
  1. Kosongkan minimal **8–10 GB** ruang pada Drive `C:` (misal menghapus file sementara/Recycle Bin/installer tidak terpakai), **atau** arahkan cache Gradle (`GRADLE_USER_HOME=D:\.gradle`) serta opsi `--build-dir` / pemindahan output build ke Drive `D:` setelah ruang `C:` cukup aman.
  2. Baru setelah itu ulangi `flutter build apk --debug` dan salin hasilnya ke `D:\EDUVIA_UAS\builds\eduvia_stage06a_debug.apk`.

### Masalah 2 — `Android Studio` / `Android Studio1` Tidak Lengkap & `cmdline-tools` Hilang
- **Penyebab:** Terdapat 3 folder di `C:\Program Files\Android\` (`Android Studio`, `Android Studio1`, `Android Studio2`), dan hanya `Android Studio2` yang berisi JBR lengkap (`openjdk 25.0.3`). Selain itu, komponen `cmdline-tools` belum terinstal di `C:\Users\LOQ\AppData\Local\Android\sdk`.
- **Tindakan yang Sudah Dilakukan:** Mengarahkan `flutter config --android-studio-dir` dan `--jdk-dir` ke `C:\Program Files\Android\Android Studio2` dan `\jbr` tanpa menginstal JDK baru maupun menghapus folder lain.
- **Rekomendasi untuk `cmdline-tools` & Lisensi SDK:**
  1. Buka **Android Studio** → **Settings / More Actions → SDK Manager → tab SDK Tools**.
  2. Centang **Android SDK Command-line Tools (latest)** lalu klik **Apply/OK** untuk menginstal *(pastikan ruang disk `C:` sudah dilegakan terlebih dahulu)*.
  3. Setelah terpasang, jalankan:
     `C:\Users\LOQ\Documents\flutter\bin\flutter.bat doctor --android-licenses` dan tekan `y` untuk menyetujui seluruh lisensi.
