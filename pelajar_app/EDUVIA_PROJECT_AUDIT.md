# AUDIT TEKNIS PROYEK FLUTTER — EDUVIA (`flutter_app - pelajar`)

**Tanggal Audit:** 16 Desember 2026  
**Direktori Proyek:** `c:\Users\LOQ\Documents\flutter_app - pelajar`  
**Status Audit:** Read-only (tidak ada modifikasi kode, dependensi, aset, maupun konfigurasi Android/iOS).

---

## Ringkasan Status Verifikasi

| Kategori Pemeriksaan | Status | Keterangan / Bukti |
|---|---|---|
| Analisis Statis (`flutter analyze`) | **Sudah Diverifikasi** | Lulus tanpa error maupun warning (`No issues found! (ran in 13.0s)`). |
| Pengujian Widget (`flutter test`) | **Sudah Diverifikasi** | `35/35` test case di `test/widget_test.dart` lulus (`All tests passed!`). |
| Inspeksi Kode Sumber & Konfigurasi | **Sudah Diverifikasi** | Seluruh 39 file Dart di `lib/`, 16 aset di `assets/images/`, `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, konfigurasi `android/`, dan `ios/Runner/Info.plist` telah dibaca dan diperiksa. |
| Build & Eksekusi Perangkat/Emulator (`flutter run` / `flutter build apk`) | **Belum Diuji** | Tidak dijalankan pada sesi audit ini (folder `build/` terdeteksi dari build sebelumnya, namun kompilasi APK/IPA aktual tidak diuji ulang). |
| Koneksi Jaringan / API / Firebase Runtime | **Belum Diuji** | Tidak ada dependensi jaringan, endpoint backend, maupun konfigurasi Firebase pada proyek saat ini. |

---

## 1. Ringkasan Proyek

- **Nama Paket (`pubspec.yaml`):** `flutter_app` (`version: 1.0.0+1`, `publish_to: 'none'`)
- **Nama Aplikasi UI & Manifest:**
  - `MaterialApp.title`: `'EDUVIA'` (`lib/main.dart`)
  - Android `application android:label`: `"flutter_app"` (`android/app/src/main/AndroidManifest.xml`), `applicationId`: `"com.example.flutter_app"` (`android/app/build.gradle.kts`)
  - iOS `CFBundleDisplayName`: `Flutter App`, `CFBundleName`: `flutter_app` (`ios/Runner/Info.plist`)
- **Lingkungan SDK (`pubspec.yaml`):** Dart SDK `^3.13.5` (`environment.sdk: ^3.13.5`).
- **Orientasi Layar:** Dikunci ke **Mobile Portrait** (`portraitUp`, `portraitDown`) pada `main()` (`lib/main.dart`) dan `SplashScreen.initState()` (`lib/screens/splash_screen.dart`).
- **Tema & Entry Point:**
  - `EduviaApp` (dengan `typedef MyApp = EduviaApp`) menggunakan `MaterialApp` (`useMaterial3: true`, `scaffoldBackgroundColor: Color(0xFFFFFAF5)`, `fontFamily: 'Roboto'`, `ColorScheme.fromSeed(seedColor: Color(0xFF8BE2E5))`).
  - `initialRoute: '/'` dengan 13 named routes (`/`, `/onboarding`, `/login`, `/register`, `/main`, `/home`, `/explore`, `/my-courses`, `/profile`, `/cart`, `/checkout`, `/payment-success`, `/detail`), sementara navigasi antarhalaman di dalam screen umumnya menggunakan `Navigator.push` / `pushReplacement` / `pushAndRemoveUntil` dengan `MaterialPageRoute`.
- **Arsitektur Saat Ini:** Aplikasi masih berstatus **frontend prototype / UI-driven dengan state in-memory** (`ChangeNotifier` singleton `AppService` dan `UserSession`). Belum ada komunikasi HTTP/REST API, belum ada penyimpanan lokal persisten, dan belum ada integrasi Firebase.

---

## 2. Struktur Direktori Lengkap

```text
flutter_app - pelajar/
├── .dart_tool/                      # Cache tooling Dart/Flutter
├── .idea/                           # Konfigurasi IDE
├── android/                         # Konfigurasi proyek Android (Gradle 9.3.1, AGP 9.1.0, Kotlin 2.4.0)
│   ├── app/
│   │   ├── build.gradle.kts
│   │   └── src/
│   │       ├── debug/AndroidManifest.xml
│   │       ├── main/
│   │       │   ├── AndroidManifest.xml
│   │       │   ├── java/io/flutter/plugins/GeneratedPluginRegistrant.java
│   │       │   ├── kotlin/com/example/flutter_app/MainActivity.kt
│   │       │   └── res/             # drawable, mipmap-*, values, values-night
│   │       └── profile/AndroidManifest.xml
│   ├── gradle/wrapper/
│   ├── build.gradle.kts
│   ├── gradle.properties
│   ├── local.properties
│   └── settings.gradle.kts
├── assets/
│   └── images/                      # 16 file PNG (logo, onboarding, thumbnail kursus)
│       ├── course_canva.png
│       ├── course_document_db.png
│       ├── course_english1.png
│       ├── course_english2.png
│       ├── course_flutter.png
│       ├── course_flutter_thumb.png # Tidak direferensikan di kode Dart saat ini
│       ├── course_pinterest.png
│       ├── course_python.png
│       ├── course_relational.png
│       ├── course_sql.png
│       ├── course_uiux.png
│       ├── course_web.png
│       ├── logo_eduvia.png
│       ├── onboarding_1.png
│       ├── onboarding_2.png
│       └── onboarding_3.png
├── build/                           # Hasil build sebelumnya
├── ios/                             # Konfigurasi iOS (Runner, Info.plist, Storyboards)
├── linux/                           # Konfigurasi desktop Linux
├── macos/                           # Konfigurasi desktop macOS
├── web/                             # Konfigurasi Web
├── windows/                         # Konfigurasi desktop Windows
├── lib/                             # 39 file Dart
│   ├── main.dart
│   ├── core/
│   │   ├── app_color.dart
│   │   └── dummy_data.dart
│   ├── model/
│   │   ├── cart_item_model.dart
│   │   └── course_model.dart        # Re-export ke ../models/course_model.dart
│   ├── models/
│   │   └── course_model.dart        # Model utama: Course (+ CourseModel typedef), CartCourseItem, MyCourseItem
│   ├── screen/                      # 14 file barrel re-export ke lib/screens/
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   └── register_screen.dart
│   │   ├── cart/
│   │   │   ├── cart_screen.dart
│   │   │   ├── checkout_screen.dart
│   │   │   └── payment_success_screen.dart
│   │   ├── detail/
│   │   │   └── course_detail_screen.dart
│   │   ├── explore/
│   │   │   └── explore_screen.dart
│   │   ├── home/
│   │   │   ├── home_screen.dart
│   │   │   └── notification_screen.dart
│   │   ├── my_courses/
│   │   │   └── my_courses_screen.dart
│   │   ├── profile/
│   │   │   └── profile_screen.dart
│   │   ├── main_navigation.dart
│   │   ├── onboarding_screen.dart
│   │   └── splash_screen.dart
│   ├── screens/                     # 15 file implementasi UI aktual seluruh halaman
│   │   ├── cart_screen.dart
│   │   ├── checkout_screen.dart
│   │   ├── course_detail_screen.dart
│   │   ├── course_videos_screen.dart
│   │   ├── explore_catalog_screen.dart
│   │   ├── home_screen.dart
│   │   ├── login_screen.dart
│   │   ├── main_navigation_screen.dart
│   │   ├── my_courses_screen.dart
│   │   ├── notification_screen.dart
│   │   ├── onboarding_screen.dart
│   │   ├── payment_success_screen.dart
│   │   ├── profile_screen.dart
│   │   ├── register_screen.dart
│   │   └── splash_screen.dart
│   ├── services/
│   │   ├── app_service.dart         # Singleton ChangeNotifier untuk Keranjang & Kursus Saya
│   │   └── user_session.dart        # UserModel & Singleton ChangeNotifier untuk Sesi Mahasiswa
│   └── widgets/
│       ├── course_card.dart         # Komponen kartu kursus legacy (tidak dipakai oleh lib/screens/)
│       └── custom_dialog.dart       # Helper dialog legacy (tidak dipakai oleh lib/screens/)
├── test/
│   └── widget_test.dart             # 35 widget tests terverifikasi lulus
├── analysis_options.yaml
├── EDUVIA_PROJECT_AUDIT.md          # Laporan audit ini
├── flutter_app.iml
├── pubspec.lock
├── pubspec.yaml
└── README.md
```

### Analisis Duplikasi Folder `model/` vs `models/` dan `screen/` vs `screens/`

- **`lib/screen/` vs `lib/screens/`:**
  - Tidak berisi implementasi UI ganda yang berbeda. Seluruh **14 file di `lib/screen/`** hanya berupa *barrel/re-export stub* (`export '../../screens/...'` atau `export '../screens/...'`) yang meneruskan ke file aktual di `lib/screens/`.
  - `lib/screens/` berisi **15 file implementasi penuh** (termasuk `course_videos_screen.dart` yang tidak memiliki stub di `lib/screen/`).
  - `lib/main.dart` dan `test/widget_test.dart` mengimpor langsung dari `lib/screens/`, sehingga `lib/screen/` saat ini bersifat **lapisan kompatibilitas/struktur historis tanpa pemakai aktif**.
- **`lib/model/` vs `lib/models/`:**
  - `lib/models/course_model.dart` adalah sumber utama definisi kelas `Course` (beserta `typedef CourseModel = Course;`), `CartCourseItem`, dan `MyCourseItem`.
  - `lib/model/course_model.dart` hanya melakukan `export '../models/course_model.dart';`.
  - `lib/model/cart_item_model.dart` mendefinisikan `CartItemModel` (kompatibilitas lama) yang **hanya dipakai oleh `lib/core/dummy_data.dart`** (yang juga tidak diimpor oleh `lib/screens/` maupun `lib/main.dart`).

---

## 3. Daftar Halaman Aplikasi

Seluruh implementasi halaman berada di `lib/screens/`:

1. `SplashScreen` (`lib/screens/splash_screen.dart`, route `/`)
2. `OnboardingScreen` (`lib/screens/onboarding_screen.dart`, route `/onboarding`)
3. `LoginScreen` (`lib/screens/login_screen.dart`, route `/login`)
4. `RegisterScreen` (`lib/screens/register_screen.dart`, route `/register`)
5. `MainNavigationScreen` (`lib/screens/main_navigation_screen.dart`, route `/main`, alias `MainNavigation`)
6. `HomeScreen` (`lib/screens/home_screen.dart`, route `/home`)
7. `ExploreCatalogScreen` (`lib/screens/explore_catalog_screen.dart`, route `/explore`)
8. `NotificationScreen` (`lib/screens/notification_screen.dart`, tanpa named route di `main.dart`)
9. `CourseDetailScreen` (`lib/screens/course_detail_screen.dart`, route `/detail`)
10. `CartScreen` (`lib/screens/cart_screen.dart`, route `/cart`)
11. `CheckoutScreen` (`lib/screens/checkout_screen.dart`, route `/checkout`)
12. `PaymentSuccessScreen` (`lib/screens/payment_success_screen.dart`, route `/payment-success`)
13. `MyCoursesScreen` (`lib/screens/my_courses_screen.dart`, route `/my-courses`)
14. `CourseVideosScreen` (`lib/screens/course_videos_screen.dart`, tanpa named route di `main.dart`)
15. `ProfileScreen` (`lib/screens/profile_screen.dart`, route `/profile`)

---

## 4. Fungsi Masing-Masing Halaman

| Halaman | Kelas & Tipe | Fungsi Utama & Alur Navigasi |
|---|---|---|
| `splash_screen.dart` | `SplashScreen` (`StatefulWidget`) + `EduviaLogoFallback` (`CustomPaint`) | Menampilkan animasi 4 tahap berurutan (cyan `#8BE2E5` → putih `#FAFAFA` → krem `#FFFAF5` + fade-in logo/judul → gradasi + tombol `Mulai`). Tombol `Mulai` mengarahkan ke `OnboardingScreen` (`pushReplacement`). |
| `onboarding_screen.dart` | `OnboardingScreen` (`StatefulWidget`) | Menampilkan 3 slide pengenalan fitur EDUVIA (`PageView` + dot indicator + tombol `SKIP` dan `NEXT`). Selesai atau `SKIP` mengarahkan ke `LoginScreen` (`pushReplacement`). |
| `login_screen.dart` | `LoginScreen` (`StatefulWidget`) | Form masuk dengan validasi kolom kosong, regex format email, dan panjang password minimal 6 karakter. Memanggil `UserSession.instance.login(...)` dan menavigasi ke `MainNavigationScreen` (`pushReplacement`). Link `Daftar` membuka `RegisterScreen`; link `Forgot Password?` saat ini `onTap: () {}` (kosong). |
| `register_screen.dart` | `RegisterScreen` (`StatefulWidget`) | Form pendaftaran 7 kolom kapsul (Nama Mahasiswa, NIM, Fakultas, Jurusan, Email, Password, Ulang Password) di dalam `SafeArea` + `SingleChildScrollView`. Validasi kelengkapan seluruh field, format email, panjang password ≥ 6, dan konfirmasi password. Menyimpan ke `UserSession.instance.register(...)`, menampilkan pop-up `"Pendaftaran sukses"`, lalu mengarahkan ke `LoginScreen` dengan email/password terisi otomatis. |
| `main_navigation_screen.dart` | `MainNavigationScreen` (`StatefulWidget`) | Container navigasi utama dengan `IndexedStack` dan bottom navigation bar 4 tab (`Beranda`, `Explore`, `Kursus Saya`, `Profile`). Menghubungkan pemilihan kategori dari `HomeScreen` langsung ke tab `ExploreCatalogScreen` dengan `ValueKey(_exploreCategory)`. |
| `home_screen.dart` | `HomeScreen` (`StatelessWidget`) | Menampilkan header gradasi cyan, tombol keranjang (`CartScreen`) & lonceng (`NotificationScreen`), search bar (mengarahkan ke Explore), 5 tombol kategori, banner `"Upgrade Skill Kamu"`, dan daftar horizontal `"Kelas Populer"`. Kartu kategori `Programming` membuka `CourseDetailScreen`; selain `Programming` memicu dialog `"Halaman Ini Belum Tersedia..."`. |
| `explore_catalog_screen.dart` | `ExploreCatalogScreen` (`StatefulWidget`) | Eksplorasi katalog dengan search bar real-time (`_searchController`), 6 chip filter (`Semua`, `Programming`, `Design`, `Basis Data`, `Language`, `Lainnya`), empty state untuk `Lainnya`, serta navigasi ke `CourseDetailScreen` khusus kategori `Programming` (lainnya menampilkan dialog belum tersedia). |
| `notification_screen.dart` | `NotificationScreen` (`StatelessWidget`) | Menampilkan AppBar `"Notifikasi"`, tampilan empty state statis (`"Kamu belum memiliki notifikasi..."`), dan bottom bar tiruan (item `Beranda` & `Explore` melakukan `Navigator.pop`, item `Kursus Saya` & `Profile` tanpa `onTap`). |
| `course_detail_screen.dart` | `CourseDetailScreen` (`StatelessWidget`) | Menampilkan preview banner video (klik Play memunculkan pop-up `"Vedio Berhasil di Putar"`), badge kategori, judul, ringkasan, kotak statistik rating & siswa, deskripsi, tombol tambah ke keranjang (`AppService.instance.addToCart` + pop-up `"Dimasukkan ke Keranjang"`), dan tombol `"Beli Kursus"` ke `CheckoutScreen`. |
| `cart_screen.dart` | `CartScreen` (`StatefulWidget`) | Mendengarkan `AppService.instance`. Menampilkan daftar item keranjang (atau empty state jika kosong), seleksi **1 item aktif** per transaksi, total pembayaran dinamis, hapus per-item atau bersihkan semua keranjang dengan konfirmasi, validasi jika belum memilih item, dan tombol `"Bayar dan mulai belajar"` menuju `CheckoutScreen`. |
| `checkout_screen.dart` | `CheckoutScreen` (`StatefulWidget`) | Menampilkan ringkasan 1 kursus yang dipesan, 5 opsi metode pembayaran (`Bank BCA`, `BSI`, `COD`, `QRIS`, `Bank Mandiri`), validasi jika metode belum dipilih, dan saat bayar memanggil `AppService.instance.purchaseCourse(...)` lalu berpindah ke `PaymentSuccessScreen`. |
| `payment_success_screen.dart` | `PaymentSuccessScreen` (`StatelessWidget`) | Menampilkan konfirmasi `"Pembayaran Berhasil!"` dengan tombol `"Lihat kursus saya"` (`MainNavigationScreen(initialIndex: 2)`) dan `"Kembali ke Beranda"` (`MainNavigationScreen(initialIndex: 0)`). |
| `my_courses_screen.dart` | `MyCoursesScreen` (`StatefulWidget`) | Mendengarkan `AppService.instance.myPurchasedCourses`. Menampilkan kursus yang sudah dibeli (atau empty state bila kosong), fitur hapus satuan/semua kursus dengan dialog konfirmasi, dan tombol `"Mulai"` menuju `CourseVideosScreen`. |
| `course_videos_screen.dart` | `CourseVideosScreen` (`StatelessWidget`) | Menampilkan daftar 3 kartu video materi untuk kursus terpilih. Saat kartu/tombol Play ditekan, menampilkan pop-up `"Fitur sedang dalam Tahap Pengembangan Terima Kasih"`. |
| `profile_screen.dart` | `ProfileScreen` (`StatefulWidget`) | Mendengarkan `UserSession.instance` via `AnimatedBuilder`. Menampilkan kartu profil dinamis (avatar huruf awal kapital `namaMahasiswa`, nama, email, NIM), switch `"Notifikasi"` (state lokal widget), pop-up `"Perbarui kata sandi"` (memperbarui password di `UserSession` lalu logout ke `LoginScreen`), dan tombol `"Keluar"`. |

---

## 5. Fitur yang Sudah Berfungsi dan Bukti Pemeriksaannya

Berikut fitur-fitur yang **sudah berfungsi secara interaktif di sisi klien (in-memory)** beserta bukti pemeriksaannya:

1. **Animasi Splash Screen 4 Tahap & Fallback Vektor Logo:**
   - *Bukti:* `lib/screens/splash_screen.dart` + teruji di `test/widget_test.dart` (`SplashScreen renders all 4 transition stages accurately`, `EduviaLogoFallback renders custom vector illustration without crashing`).
2. **Onboarding 3 Slide & Navigasi ke Login:**
   - *Bukti:* `lib/screens/onboarding_screen.dart` + teruji di `test/widget_test.dart` (`OnboardingScreen slides through 3 pages with NEXT and navigates to LoginScreen`).
3. **Validasi Form Registrasi & Login + Shared State Mahasiswa (`UserSession`):**
   - Validasi kolom kosong, regex email, panjang password ≥ 6, kesamaan konfirmasi password, penyimpanan data mahasiswa (`namaMahasiswa`, `nim`, `fakultas`, `jurusan`, `email`, `password`) di `UserSession`, pencocokan email saat login, dan sinkronisasi tampilan ke `ProfileScreen`.
   - *Bukti:* `lib/screens/register_screen.dart`, `lib/screens/login_screen.dart`, `lib/services/user_session.dart`, `lib/screens/profile_screen.dart` + teruji di `test/widget_test.dart` (test case `LoginScreen`, `RegisterScreen`, dan `UserSession shared state connects RegisterScreen, LoginScreen, and ProfileScreen dynamically`).
4. **Katalog Kursus, Pencarian Real-time, dan Filter Kategori:**
   - Pencarian judul/pemateri/kategori dan filter chip pada `ExploreCatalogScreen` serta integrasi tap kategori dari `HomeScreen`.
   - *Bukti:* `lib/models/course_model.dart` (`Course.filter`), `lib/screens/explore_catalog_screen.dart`, `lib/screens/main_navigation_screen.dart` + teruji di `test/widget_test.dart`.
5. **Alur Keranjang, Checkout, Pembelian, dan Kursus Saya (`AppService`):**
   - Tambah ke keranjang (dengan pencegahan duplikasi), pilih item, hapus satuan/kosongkan keranjang, pilih metode pembayaran, proses beli (`purchaseCourse` memindahkan kursus ke `myPurchasedCourses` dan menghapus dari `cartItems`), dan hapus dari `MyCoursesScreen`.
   - *Bukti:* `lib/services/app_service.dart`, `lib/screens/cart_screen.dart`, `lib/screens/checkout_screen.dart`, `lib/screens/my_courses_screen.dart` + teruji di `test/widget_test.dart` (`Dynamic Cart Flow...`, `Dynamic Purchase Flow...`).
6. **Pengaturan Profil (Switch Notifikasi UI, Perbarui Kata Sandi di Memori, Logout):**
   - *Bukti:* `lib/screens/profile_screen.dart` + teruji di `test/widget_test.dart` (`ProfileScreen renders Frame 1...`, `ProfileScreen password dialog workflow...`, `ProfileScreen Keluar button...`).
7. **Analisis Statis & Regresi Suite Lengkap:**
   - *Bukti:* `flutter analyze` exit code `0` (`No issues found!`) dan `flutter test` exit code `0` (`35/35` tests passed).

---

## 6. Fitur yang Masih Berupa Tampilan atau Data Dummy

1. **Autentikasi Nyata (Backend/Firebase Auth):**
   - `LoginScreen` tidak memverifikasi kecocokan password terhadap server atau database; login apa pun dengan format email valid dan panjang password ≥ 6 akan berhasil masuk ke `MainNavigationScreen`.
   - `RegisterScreen` hanya menyimpan 1 objek `_registeredUser` di memori RAM; data hilang jika aplikasi ditutup (*restart*).
   - Link `"Forgot Password?"` di `LoginScreen` (`onTap: () {}`) belum memiliki implementasi.
2. **Data Katalog Kursus Statis (`Course.allCourses`):**
   - 11 kursus di `lib/models/course_model.dart` bersifat `const` hardcoded (ditambah data legacy yang tidak sinkron di `lib/core/dummy_data.dart`).
   - Pada `CourseDetailScreen`: nilai rating (`4.5 (1000k)`), tanggal update (`Update 20 oktober`), harga coret (`Rp. 219.000`), dan harga/teks khusus (`_isPython`, `_isLaravel`) masih di-hardcode di dalam widget alih-alih membaca penuh dari properti `Course`.
3. **Kursus Non-Programming Belum Tersedia:**
   - Mengklik kursus kategori `Design`, `Basis Data`, atau `Language` di `HomeScreen` maupun `ExploreCatalogScreen` selalu memunculkan pop-up `"Halaman Ini Belum Tersedia Silakan Pilih Yang Lainnya Selain Kategori programming"`.
4. **Pemutar Video Pembelajaran:**
   - Tombol Play di `CourseDetailScreen` hanya memunculkan dialog `"Vedio Berhasil di Putar"`.
   - 3 kartu video di `CourseVideosScreen` adalah daftar statis (`itemCount: 3`) yang judul/pengajarnya mengulang data `MyCourseItem`, dan saat diklik hanya menampilkan dialog `"Fitur sedang dalam Tahap Pengembangan Terima Kasih"`.
5. **Pembayaran & Transaksi:**
   - Pemilihan 5 metode pembayaran di `CheckoutScreen` (BCA, BSI, COD, QRIS, Mandiri) hanya mengubah warna highlight UI tanpa integrasi payment gateway, pembuatan kode VA/QRIS, ataupun pencatatan riwayat transaksi di backend.
6. **Notifikasi & Switch Notifikasi:**
   - `NotificationScreen` hanya menampilkan empty state statis; tombol `Kursus Saya` & `Profile` pada bottom bar halaman ini tidak memiliki aksi (`onTap` null).
   - Switch `"Notifikasi"` di `ProfileScreen` hanya mengubah state boolean lokal `_isNotificationEnabled` di widget (hilang saat pindah/rebuild di luar `IndexedStack`, tidak tersambung ke `UserSession` maupun FCM).
7. **Ubah Kata Sandi (`ProfileScreen`):**
   - Dialog `"Perbarui kata sandi"` tidak memvalidasi kecocokan `"Masukkan sandi lama"` terhadap `UserSession.instance.password` dan tidak memvalidasi panjang minimal `"Masukkan sandi Baru"` (cukup tidak kosong).

---

## 7. Model dan Struktur Data yang Tersedia

1. **`Course` (alias `CourseModel`)** — `lib/models/course_model.dart`:
   - Properti: `id`, `title`, `instructor`, `rating`, `reviewText`, `reviewCount`, `price`, `priceFormatted`, `category`, `assetImage`, `description`, `studentCount`, `originalPrice`, `updateDate`, `tag`, `fallbackColor`, `fallbackIcon`.
   - Method/Getter: `isProgramming`, `popularCourses`, `catalogSemuaCourses`, `filter({category, query})`, `toCartCourseItem()`, `toMyCourseItem()`.
   - **Catatan API:** Belum memiliki `fromJson` / `toJson` dan masih mencampur field UI Flutter (`Color`, `IconData`, `assetImage` lokal) dengan data domain.
2. **`CartCourseItem`** — `lib/models/course_model.dart`:
   - Properti: `id`, `title`, `instructor`, `rating`, `price`, `priceFormatted`, `assetImage`, `fallbackColor`, `fallbackIcon`.
   - Method: `fromCourse(Course)`, `toCourse()`, dan daftar statis `defaultCartItems`.
3. **`MyCourseItem`** — `lib/models/course_model.dart`:
   - Properti: `id`, `title`, `instructor`, `assetImage`, `fallbackColor`, `fallbackLabel`, `fallbackIcon`.
   - Method: `fromCourse(Course)`, `toCourse()`, dan daftar statis `defaultCourses`.
4. **`CartItemModel`** — `lib/model/cart_item_model.dart` (legacy):
   - Wrapper `CourseModel course` dan `bool isSelected`. Hanya dipakai oleh `DummyData`.
5. **`UserModel`** — `lib/services/user_session.dart`:
   - Properti: `namaMahasiswa`, `nim`, `fakultas`, `jurusan`, `email`, `password`.
   - Method: `copyWith(...)`.
   - **Catatan:** Belum memiliki `uid` (Firebase UID), `id` (database ID Laravel), `token` (Bearer/Sanctum token), `fcmToken`, `role`, maupun `fromJson`/`toJson`.
6. **`PaymentMethodOption`** — `lib/screens/checkout_screen.dart`:
   - Properti: `id`, `name`, `Widget logo`.

---

## 8. Analisis `services/` dan `core/` serta `widgets/`

### `lib/services/`
- **`app_service.dart` (`AppService extends ChangeNotifier`):**
  - Mengelola `List<Course> cartItems` dan `List<Course> myPurchasedCourses` secara in-memory (keduanya diawali kosong `[]`).
  - Menyediakan `addToCart`, `removeFromCart`, `removeFromCartAt`, `clearCart`, `isInCart`, `purchaseCourse`, `removePurchasedCourse`, `removePurchasedCourseAt`, `clearPurchasedCourses`, `isPurchased`, dan `reset`.
  - Kekuatan: Bersih, berbasis `ChangeNotifier`, mencegah duplikasi berdasarkan `id` atau `title.toLowerCase()`.
  - Keterbatasan: Data tidak persisten antar sesi, belum sinkron dengan user yang login (jika user `logout` lalu login akun berbeda, isi keranjang dan kursus terbeli tetap terbawa selama aplikasi tidak di-restart), dan hanya mendukung 1 item per checkout pada UI `CartScreen`.
- **`user_session.dart` (`UserSession extends ChangeNotifier`):**
  - Menyimpan `_registeredUser` (hanya 1 user terakhir yang daftar) dan `_currentUser` (default `'Eduvia'`, NIM `'-'`, email `'Eduvia.@email.com'`).
  - Menyediakan `register`, `login`, `updatePassword`, `logout`, `reset`.
  - Keterbatasan: Tidak ada validasi password saat `login`, hanya menyimpan 1 user terdaftar di RAM, belum menyimpan auth token maupun status autentikasi persisten.

### `lib/core/`
- **`app_color.dart` (`AppColor`):**
  - Mendefinisikan palet warna terpusat (`primary: 0xFF70D6E2`, `textDark`, `border`, dll.), **namun tidak diimpor oleh satu pun halaman di `lib/screens/`** (seluruh halaman di `lib/screens/` mendefinisikan konstanta warna `static const Color` masing-masing).
- **`dummy_data.dart` (`DummyData`):**
  - Berisi daftar statis `courses` dan `cartItems` dengan beberapa perbedaan data dibanding `Course.allCourses` (contoh: harga Desain UI/UX `209000` vs `299000`, nama instruktur `Pak Rizki` vs `Pak Faki`). **Tidak digunakan di `main.dart` maupun `lib/screens/`.**

### `lib/widgets/`
- **`course_card.dart` (`CourseCard`)** dan **`custom_dialog.dart` (`CustomDialog`)**:
  - Keduanya hanya mengimpor `../core/app_color.dart` dan `../model/course_model.dart`, dan **tidak dipakai oleh halaman mana pun di `lib/screens/`** (halaman di `lib/screens/` membangun kartu dan dialognya secara inline).

---

## 9. Kondisi Dependensi

Berdasarkan `pubspec.yaml` dan `pubspec.lock`:

- **Runtime Dependencies:**
  - `flutter` (SDK)
  - `cupertino_icons: ^1.0.8` (terkunci `1.0.9` di `pubspec.lock`)
- **Dev Dependencies:**
  - `flutter_test` (SDK)
  - `flutter_lints: ^6.0.0` (terkunci `6.0.0` di `pubspec.lock`)
- **Dependensi yang Belum Tersedia untuk Pengembangan UAS:**
  - **Firebase:** belum ada `firebase_core`, `firebase_auth`, `firebase_messaging`, `cloud_firestore`, `flutter_local_notifications`.
  - **REST API & Network:** belum ada `http` maupun `dio`.
  - **Penyimpanan Lokal / Token:** belum ada `shared_preferences` atau `flutter_secure_storage`.
  - **State Management / Utility (opsional jika dibutuhkan):** saat ini memakai bawaan Flutter `ChangeNotifier` (cukup memadai tanpa wajib menambah `provider`/`bloc`, atau bisa ditingkatkan sesuai kebutuhan).
- **Aset (`pubspec.yaml`):**
  - Mendeklarasikan `- assets/images/`. Seluruh 16 gambar PNG tersedia di folder `assets/images/`.

---

## 10. Kesiapan Proyek untuk Firebase

**Status Saat Ini: Belum Siap (0% terkonfigurasi), namun struktur Gradle/Android modern sudah mendukung.**

Temuan pemeriksaan konfigurasi:
1. **File Konfigurasi & Kode Firebase:**
   - `google-services.json` **tidak ditemukan** di `android/app/` atau direktori mana pun.
   - `GoogleService-Info.plist` **tidak ditemukan** di `ios/Runner/`.
   - `lib/firebase_options.dart` **tidak ditemukan**.
   - Tidak ada pemanggilan `Firebase.initializeApp()` di `lib/main.dart`.
2. **Konfigurasi Gradle Android:**
   - `android/settings.gradle.kts`: memakai `com.android.application` versi `9.1.0` dan `org.jetbrains.kotlin.android` versi `2.4.0`, Gradle wrapper `9.3.1` (`gradle-wrapper.properties`). Belum ada plugin `com.google.gms.google-services`.
   - `android/app/build.gradle.kts`:
     - `namespace` dan `applicationId` masih default template: `"com.example.flutter_app"`. (Sangat disarankan mengganti ke package ID unik sebelum mendaftarkan app di Firebase Console).
     - `minSdk = flutter.minSdkVersion`, `compileSdk = flutter.compileSdkVersion`, `targetSdk = flutter.targetSdkVersion`, Java 17 (`JavaVersion.VERSION_17`).
3. **Izin & Manifest Android (`android/app/src/main/AndroidManifest.xml`):**
   - Belum memiliki `<uses-permission android:name="android.permission.INTERNET"/>` (wajib ditambahkan untuk release build saat berkomunikasi dengan Firebase/API).
   - Belum memiliki `<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>` (diperlukan untuk FCM di Android 13+ / API 33+).
   - Belum ada konfigurasi channel notifikasi atau background message handler jika akan memakai `firebase_messaging`.
4. **Dampak Arsitektur Autentikasi:**
   - `RegisterScreen` memiliki 4 field akademik mahasiswa (`namaMahasiswa`, `nim`, `fakultas`, `jurusan`). Firebase Authentication (`firebase_auth`) secara bawaan hanya menyimpan `email`, `password`, dan `displayName`. Data NIM, Fakultas, dan Jurusan **harus dikirim ke backend Laravel (atau Firestore)** setelah registrasi Firebase berhasil.

---

## 11. Kesiapan Proyek untuk REST API Laravel

**Status Saat Ini: Belum Terhubung, namun model & service layer sudah terisolasi sehingga cukup mudah diadaptasi.**

Aspek kesiapan:
1. **Belum Ada HTTP Client & Konfigurasi Base URL:**
   - Belum ada `http`/`dio`, belum ada `ApiClient` / interceptor untuk header `Accept: application/json` dan `Authorization: Bearer <token>`.
   - `AndroidManifest.xml` belum mendeklarasikan izin `INTERNET` (dan `android:usesCleartextTraffic="true"` atau `network_security_config.xml` jika selama pengembangan mengakses server Laravel lokal via HTTP `http://10.0.2.2:8000` / IP LAN).
2. **Kesiapan Model Data (`Course`, `UserModel`):**
   - Model saat ini belum memiliki serialisasi JSON (`factory ...fromJson(Map<String, dynamic>)` dan `toJson()`).
   - Field `assetImage` pada `Course` saat ini menggunakan path lokal (`Image.asset(...)`). Jika gambar kursus berasal dari storage Laravel (`https://.../storage/...`), UI di `HomeScreen`, `ExploreCatalogScreen`, `CourseDetailScreen`, `CartScreen`, `CheckoutScreen`, dan `MyCoursesScreen` perlu mendukung `Image.network` (atau helper widget gambar yang mendukung URL & asset fallback).
3. **Kesiapan Service Layer (`AppService` & `UserSession`):**
   - Karena halaman-halaman utama sudah terpusat ke `AppService` dan `UserSession` (`ChangeNotifier`), transisi ke REST API dapat dilakukan secara bertahap dengan menambahkan repository/service API di `lib/services/` tanpa harus merombak seluruh struktur UI.
   - Perlu penambahan state `isLoading` dan penanganan error jaringan (`try-catch`) pada alur login, register, fetch katalog, checkout, dan kursus saya.
4. **Kesiapan Data Profil & Auth:**
   - `RegisterScreen` sudah mengumpulkan `namaMahasiswa`, `nim`, `fakultas`, `jurusan`, `email`, `password` — sangat selaras dengan payload endpoint registrasi mahasiswa di Laravel (`POST /api/register`).

---

## 12. Potensi Masalah dan Risiko Perubahan

1. **Kompatibilitas Android Gradle Plugin (AGP 9.1.0) & Gradle 9.3.1:**
   - Proyek menggunakan toolchain yang sangat baru (`AGP 9.1.0`, `Kotlin 2.4.0`, `Gradle 9.3.1`). Saat menambahkan plugin `firebase_core`, `firebase_auth`, `firebase_messaging`, atau `com.google.gms.google-services`, ada risiko ketidakcocokan versi plugin Android lama jika versi library Firebase tidak menggunakan BOM/versi terbaru, atau jika `android.newDsl=false` / `android.builtInKotlin=false` di `gradle.properties` memicu konflik saat sync Gradle. **Wajib diuji `flutter build apk` lebih awal setelah instalasi Firebase.**
2. **`applicationId` Masih `com.example.flutter_app`:**
   - Jika Firebase dikonfigurasi memakai `com.example.flutter_app` lalu diubah belakangan, `google-services.json` harus dibuat ulang di Firebase Console.
3. **Pengujian Widget Existing (`test/widget_test.dart`) Bergantung pada Synchronous In-Memory Navigation:**
   - Saat ini 35 widget test mengetes `LoginScreen`, `RegisterScreen`, `HomeScreen`, `CartScreen`, `CheckoutScreen`, `MyCoursesScreen`, dan `ProfileScreen` secara langsung tanpa mock HTTP/Firebase.
   - Jika `Firebase.initializeApp()` dipanggil langsung di `main()` atau `LoginScreen`/`RegisterScreen` langsung melakukan HTTP call keras tanpa dependency injection / mockable service, widget test yang ada bisa gagal (`FirebaseException: No Firebase App '[DEFAULT]' has been created`).
4. **Duplikasi & File Dead-Code (`core/`, `model/`, `screen/`, `widgets/`):**
   - Developer baru berisiko salah mengedit file stub di `lib/screen/` atau model lama di `lib/core/dummy_data.dart` & `lib/model/cart_item_model.dart` yang tidak terpakai oleh UI aktif di `lib/screens/`.
5. **Kebocoran State Antar Akun di `AppService`:**
   - Ketika `UserSession.instance.logout()` dipanggil di `ProfileScreen`, `AppService.instance.reset()` tidak dipanggil. Jika akun A logout lalu akun B login dalam sesi app yang sama, keranjang & kursus terbeli akun A masih muncul.
6. **Hardcode Konten di `CourseDetailScreen` & `CourseVideosScreen`:**
   - `CourseDetailScreen` men-hardcode teks/harga untuk Laravel/Python (`_isLaravel`, `_isPython`) dan rating statis `4.5 (1000k)`, serta membatasi akses hanya untuk `course.isProgramming`. Saat data katalog diambil dari REST API Laravel, logika hardcode ini dapat menampilkan data yang salah untuk kursus baru dari server.
7. **Inkonsistensi Kecil di UI Navigasi & Profil:**
   - `NotificationScreen` memiliki bottom bar statis di mana tab `Kursus Saya` dan `Profile` belum berfungsi.
   - Dialog `"Perbarui kata sandi"` di `ProfileScreen` belum memvalidasi sandi lama maupun panjang minimal sandi baru.
   - `TextEditingController` di `_showChangePasswordDialog` (`ProfileScreen`) dibuat lokal di dalam method tanpa `dispose()`.

---

## 13. Rekomendasi Arsitektur Pengembangan Berikutnya

1. **Tahap Persiapan & Kebersihan Infrastruktur (Sebelum Fitur Baru):**
   - Tentukan `applicationId` final (misalnya `com.eduvia.pelajar`) di `android/app/build.gradle.kts` dan `ios/` sebelum setup Firebase Console.
   - Tambahkan `<uses-permission android:name="android.permission.INTERNET"/>` (dan `POST_NOTIFICATIONS` untuk FCM) di `AndroidManifest.xml`.
   - Pisahkan konstanta warna dari setiap screen ke `lib/core/app_color.dart` secara bertahap atau pertahankan konsistensi tanpa mengubah tampilan.
   - Bersihkan atau dokumentasikan folder legacy (`lib/core/dummy_data.dart`, `lib/model/`, `lib/screen/`, `lib/widgets/`) agar tidak membingungkan tim saat integrasi API (lakukan hanya setelah disetujui).

2. **Arsitektur Layering untuk Integrasi Firebase + REST API Laravel:**
   Pertahankan kesederhanaan agar sesuai dengan skala proyek UAS:
   - `lib/core/constants/api_constants.dart` — Base URL Laravel & daftar endpoint (`/login`, `/register`, `/courses`, `/cart`, `/checkout`, `/my-courses`, `/profile`).
   - `lib/services/api_client.dart` — Pembungkus `http` atau `dio` dengan penyisipan otomatis token autentikasi (`Bearer` token dari Sanctum/JWT atau Firebase ID Token) dan parsing error standar.
   - `lib/services/auth_service.dart` — Abstraksi autentikasi (menggabungkan `firebase_auth` + sinkronisasi profil mahasiswa ke backend Laravel, serta simpan token/sesi di `shared_preferences` / `flutter_secure_storage`).
   - `lib/services/course_service.dart` & `lib/services/notification_service.dart` — Mengambil katalog/kursus/video dari Laravel serta menangani `firebase_messaging` (FCM token registration ke Laravel + handling foreground/background notification).
   - **Dependency Injection / Testability:** Buat service dapat di-mock atau di-override pada constructor/instance agar `test/widget_test.dart` tetap dapat berjalan cepat tanpa menyentuh server sungguhan.

3. **Sinkronisasi Model Data dengan Backend Laravel:**
   - Tambahkan `fromJson` dan `toJson` pada `UserModel` (`uid`, `id`, `namaMahasiswa`, `nim`, `fakultas`, `jurusan`, `email`, `fcmToken`) dan `Course` (ubah `assetImage` menjadi `imageUrl` atau tambah properti `imageUrl` dengan fallback ke aset lokal).
   - Tambahkan model `CourseVideo` / `Lesson` dan `Order` / `Transaction` untuk menggantikan data statis 3 kartu di `CourseVideosScreen` dan alur pembayaran di `CheckoutScreen`.

4. **Alur Integrasi yang Disarankan (Bertahap):**
   - **Tahap 02:** Setup Firebase (`firebase_core`, `firebase_auth`, `firebase_messaging`, `google-services.json`, `firebase_options.dart`) + uji `flutter build apk --debug`.
   - **Tahap 03:** Setup REST API Client (`http`/`dio`, `shared_preferences`) + koneksi endpoint Auth (Register + Login + Update Profile/Password) dengan Laravel.
   - **Tahap 04:** Integrasi Katalog Kursus, Detail Kursus, Keranjang, Checkout/Transaksi, dan Kursus Saya + Materi Video dari API Laravel.
   - **Tahap 05:** Integrasi Push Notification (FCM) ke `NotificationScreen` & pengaturan switch notifikasi di `ProfileScreen`, lalu verifikasi menyeluruh (`flutter analyze`, `flutter test`, dan uji perangkat nyata).
