# DATABASE DESIGN — EDUVIA (`eduvia_db`)

**Tahap:** Stage 04 — Database Design & Migration  
**Target DBMS:** MariaDB `10.4.32` (XAMPP), Charset `utf8mb4`, Collation `utf8mb4_unicode_ci`  
**Framework:** Laravel `12.77.0` (PHP `8.2.12`)  
**Sumber Kebutuhan:** Audit langsung kode aktif aplikasi Flutter (`C:\Users\LOQ\Documents\flutter_app - pelajar`)

---

## 1. Gambaran Database Eduvia

Database `eduvia_db` dirancang untuk mendukung seluruh kebutuhan aplikasi mobile Flutter **EDUVIA**, REST API Laravel (Stage 05+), Dashboard Admin Laravel Blade + AdminLTE, autentikasi **Firebase Authentication**, transaksi pembayaran, pembelajaran materi video, serta notifikasi **Firebase Cloud Messaging (FCM)**.

### Tabel Bawaan Laravel (Hasil Stage 03) yang Dipertahankan
- `users` (diperluas dengan migration tambahan yang aman)
- `password_reset_tokens`
- `sessions`
- `cache`, `cache_locks`
- `jobs`, `job_batches`, `failed_jobs`
- `migrations`

### Ringkasan Audit Kode Flutter Aktif yang Menjadi Dasar Desain
1. **Pengguna (`lib/services/user_session.dart`, `register_screen.dart`, `login_screen.dart`, `profile_screen.dart`):**
   - Pendaftaran mengumpulkan 6 input: `namaMahasiswa`, `nim`, `fakultas`, `jurusan`, `email`, `password`.
   - `ProfileScreen` menampilkan inisial huruf pertama nama, nama lengkap, email, NIM, switch `"Notifikasi"`, dan aksi `"Perbarui kata sandi"`.
   - Perlu dukungan `firebase_uid` (nullable & unique) dan `role` (`student` / `admin`) untuk login Firebase/Google serta admin web.
2. **Katalog & Kursus (`lib/models/course_model.dart`, `home_screen.dart`, `explore_catalog_screen.dart`, `course_detail_screen.dart`):**
   - File aktif adalah `lib/models/course_model.dart` (`Course`), sedangkan `lib/core/dummy_data.dart` dan `lib/model/cart_item_model.dart` adalah file legacy tidak terpakai.
   - Kategori di aplikasi: `Programming`, `Design`, `Basis Data`, `Language`, `Lainnya` (`Semua` hanyalah filter tab).
   - `Course` memiliki `title`, `instructor`, `rating`, `review_count`, `price`, `original_price`, `description`, `student_count`, `thumbnail`, `update_label`, `tag`, serta flag ketersediaan (`is_available`, `is_popular`).
3. **Materi Pembelajaran (`course_videos_screen.dart`, `course_detail_screen.dart`):**
   - Saat ini masih menampilkan 3 kartu statis dan dialog *"Fitur sedang dalam Tahap Pengembangan"*. Diperlukan tabel `lessons` dan `learning_progress`.
4. **Keranjang & Transaksi (`app_service.dart`, `cart_screen.dart`, `checkout_screen.dart`, `payment_success_screen.dart`, `my_courses_screen.dart`):**
   - `AppService` menyimpan `cartItems` dan `myPurchasedCourses` di RAM.
   - `CheckoutScreen` menyediakan 5 metode pembayaran (`bca`, `bsi`, `cod`, `qris`, `mandiri`).
   - Diperlukan tabel persisten `carts`, `cart_items`, `orders`, `order_items`, `payments`, dan `enrollments`.
5. **Notifikasi (`notification_screen.dart`, `profile_screen.dart`):**
   - `NotificationScreen` masih empty state statis dan switch notifikasi di `ProfileScreen` masih lokal widget. Diperlukan tabel `notifications` dan `device_tokens`.

---

## 2. Diagram Relasi Entitas (ERD)

```mermaid
erDiagram
    users {
        bigint id PK
        string firebase_uid UK
        string name
        string nim UK
        string fakultas
        string jurusan
        string email UK
        timestamp email_verified_at
        string password
        string role
        boolean notification_enabled
        boolean is_active
        string remember_token
        timestamps created_updated
    }

    categories {
        bigint id PK
        string name UK
        string slug UK
        string icon
        boolean is_active
        timestamps created_updated
    }

    courses {
        bigint id PK
        bigint category_id FK
        string title
        string slug UK
        string instructor
        text summary
        text description
        decimal price
        decimal original_price
        decimal rating
        int review_count
        int student_count
        string thumbnail
        string tag
        string updated_label
        boolean is_popular
        boolean is_available
        timestamps created_updated
        timestamp deleted_at
    }

    lessons {
        bigint id PK
        bigint course_id FK
        string title
        text description
        string video_url
        string thumbnail
        int duration_seconds
        int order_index
        boolean is_preview
        boolean is_published
        timestamps created_updated
    }

    carts {
        bigint id PK
        bigint user_id FK,UK
        timestamps created_updated
    }

    cart_items {
        bigint id PK
        bigint cart_id FK
        bigint course_id FK
        timestamps created_updated
    }

    orders {
        bigint id PK
        bigint user_id FK
        string order_code UK
        decimal total_amount
        string status
        text notes
        timestamps created_updated
    }

    order_items {
        bigint id PK
        bigint order_id FK
        bigint course_id FK
        string course_title
        decimal price
        timestamps created_updated
    }

    payments {
        bigint id PK
        bigint order_id FK
        bigint user_id FK
        string payment_reference UK
        string payment_method
        decimal amount
        string status
        timestamp paid_at
        json payload
        timestamps created_updated
    }

    enrollments {
        bigint id PK
        bigint user_id FK
        bigint course_id FK
        bigint order_id FK
        string status
        decimal progress_percent
        timestamp enrolled_at
        timestamp completed_at
        timestamps created_updated
    }

    learning_progress {
        bigint id PK
        bigint user_id FK
        bigint enrollment_id FK
        bigint lesson_id FK
        boolean is_completed
        int last_watched_second
        timestamp completed_at
        timestamps created_updated
    }

    notifications {
        bigint id PK
        bigint user_id FK
        string title
        text body
        string type
        json data
        boolean is_read
        timestamp read_at
        timestamp sent_at
        timestamps created_updated
    }

    device_tokens {
        bigint id PK
        bigint user_id FK
        string fcm_token UK
        string platform
        string device_name
        boolean is_active
        timestamp last_used_at
        timestamps created_updated
    }

    categories ||--o{ courses : "has many"
    courses ||--o{ lessons : "has many"
    users ||--o| carts : "has one"
    carts ||--o{ cart_items : "contains"
    courses ||--o{ cart_items : "referenced in"
    users ||--o{ orders : "places"
    orders ||--o{ order_items : "contains"
    courses ||--o{ order_items : "purchased as"
    orders ||--o{ payments : "paid via"
    users ||--o{ payments : "makes"
    users ||--o{ enrollments : "enrolled in"
    courses ||--o{ enrollments : "has enrollments"
    orders ||--o{ enrollments : "grants"
    users ||--o{ learning_progress : "tracks"
    enrollments ||--o{ learning_progress : "has progress"
    lessons ||--o{ learning_progress : "tracked on"
    users ||--o{ notifications : "receives"
    users ||--o{ device_tokens : "registers"
```

---

## 3. Daftar Tabel, Kegunaan, Kolom, dan Aturan

### A. Kelompok Pengguna

#### 1. `users` *(Tabel bawaan Laravel + Migration Tambahan `add_eduvia_fields_to_users_table`)*
- **Kegunaan:** Menyimpan akun mahasiswa (`student`) dan pengelola (`admin`), termasuk integrasi Firebase Authentication (`firebase_uid`) dan preferensi notifikasi.
- **Kolom Bawaan:**
  - `id` (`BIGINT UNSIGNED`, PK, AI)
  - `name` (`VARCHAR(255)`, NOT NULL) → menyimpan `namaMahasiswa`
  - `email` (`VARCHAR(255)`, NOT NULL, UNIQUE)
  - `email_verified_at` (`TIMESTAMP`, NULLABLE)
  - `password` (`VARCHAR(255)`, NULLABLE setelah modifikasi agar akun Google/Firebase tanpa password lokal tetap didukung)
  - `remember_token` (`VARCHAR(100)`, NULLABLE)
  - `created_at`, `updated_at` (`TIMESTAMP`, NULLABLE)
- **Kolom Tambahan:**
  - `firebase_uid` (`VARCHAR(128)`, NULLABLE, UNIQUE, after `id`)
  - `nim` (`VARCHAR(30)`, NULLABLE, UNIQUE, after `name`) — nullable agar akun admin atau login awal Google sebelum melengkapi profil tetap valid
  - `fakultas` (`VARCHAR(100)`, NULLABLE, after `nim`)
  - `jurusan` (`VARCHAR(100)`, NULLABLE, after `fakultas`)
  - `role` (`VARCHAR(20)`, NOT NULL, DEFAULT `'student'`, INDEX, after `password`) — nilai: `student`, `admin`
  - `notification_enabled` (`BOOLEAN`, NOT NULL, DEFAULT `true`, after `role`)
  - `is_active` (`BOOLEAN`, NOT NULL, DEFAULT `true`, after `notification_enabled`)

> **Alasan Tidak Memisahkan `user_profiles`:** Seluruh atribut identitas mahasiswa (`nim`, `fakultas`, `jurusan`) jumlahnya hanya 3 kolom dan memiliki relasi 1:1 mutlak dengan akun mahasiswa di `RegisterScreen` dan `ProfileScreen`. Menyimpannya pada `users` mencegah join tambahan yang tidak perlu.

---

### B. Kelompok Pembelajaran

#### 2. `categories`
- **Kegunaan:** Menyimpan kategori kursus (`Programming`, `Design`, `Basis Data`, `Language`, `Lainnya`).
- **Kolom:**
  - `id` (`BIGINT UNSIGNED`, PK, AI)
  - `name` (`VARCHAR(100)`, NOT NULL, UNIQUE)
  - `slug` (`VARCHAR(120)`, NOT NULL, UNIQUE)
  - `icon` (`VARCHAR(100)`, NULLABLE)
  - `is_active` (`BOOLEAN`, NOT NULL, DEFAULT `true`, INDEX)
  - `created_at`, `updated_at` (`TIMESTAMP`, NULLABLE)

#### 3. `courses`
- **Kegunaan:** Menyimpan data master kursus untuk katalog, beranda, detail produk, dan dashboard admin.
- **Kolom:**
  - `id` (`BIGINT UNSIGNED`, PK, AI)
  - `category_id` (`BIGINT UNSIGNED`, NOT NULL, FK → `categories.id`, `ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
  - `title` (`VARCHAR(200)`, NOT NULL, INDEX)
  - `slug` (`VARCHAR(220)`, NOT NULL, UNIQUE)
  - `instructor` (`VARCHAR(150)`, NOT NULL)
  - `summary` (`TEXT`, NULLABLE)
  - `description` (`TEXT`, NOT NULL)
  - `price` (`DECIMAL(12, 2)`, NOT NULL, DEFAULT `0.00`)
  - `original_price` (`DECIMAL(12, 2)`, NULLABLE)
  - `rating` (`DECIMAL(3, 2)`, NOT NULL, DEFAULT `4.50`)
  - `review_count` (`INT UNSIGNED`, NOT NULL, DEFAULT `0`)
  - `student_count` (`INT UNSIGNED`, NOT NULL, DEFAULT `0`)
  - `thumbnail` (`VARCHAR(255)`, NULLABLE)
  - `tag` (`VARCHAR(50)`, NULLABLE)
  - `updated_label` (`VARCHAR(100)`, NULLABLE)
  - `is_popular` (`BOOLEAN`, NOT NULL, DEFAULT `false`, INDEX)
  - `is_available` (`BOOLEAN`, NOT NULL, DEFAULT `true`, INDEX)
  - `created_at`, `updated_at` (`TIMESTAMP`, NULLABLE)
  - `deleted_at` (`TIMESTAMP`, NULLABLE — `SoftDeletes` untuk melindungi riwayat `order_items` dan `enrollments`)

#### 4. `lessons`
- **Kegunaan:** Menyimpan video/materi pembelajaran per kursus (`CourseVideosScreen` & preview di `CourseDetailScreen`).
- **Kolom:**
  - `id` (`BIGINT UNSIGNED`, PK, AI)
  - `course_id` (`BIGINT UNSIGNED`, NOT NULL, FK → `courses.id`, `ON UPDATE CASCADE`, `ON DELETE CASCADE`)
  - `title` (`VARCHAR(200)`, NOT NULL)
  - `description` (`TEXT`, NULLABLE)
  - `video_url` (`VARCHAR(255)`, NULLABLE)
  - `thumbnail` (`VARCHAR(255)`, NULLABLE)
  - `duration_seconds` (`INT UNSIGNED`, NOT NULL, DEFAULT `0`)
  - `order_index` (`INT UNSIGNED`, NOT NULL, DEFAULT `1`)
  - `is_preview` (`BOOLEAN`, NOT NULL, DEFAULT `false`)
  - `is_published` (`BOOLEAN`, NOT NULL, DEFAULT `true`)
  - `created_at`, `updated_at` (`TIMESTAMP`, NULLABLE)
- **Index:** Composite index `(course_id, order_index)`.

#### 5. `enrollments`
- **Kegunaan:** Menyimpan hak akses/kepemilikan kursus oleh mahasiswa (menggantikan `AppService.myPurchasedCourses`).
- **Kolom:**
  - `id` (`BIGINT UNSIGNED`, PK, AI)
  - `user_id` (`BIGINT UNSIGNED`, NOT NULL, FK → `users.id`, `ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
  - `course_id` (`BIGINT UNSIGNED`, NOT NULL, FK → `courses.id`, `ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
  - `order_id` (`BIGINT UNSIGNED`, NULLABLE, FK → `orders.id`, `ON UPDATE CASCADE`, `ON DELETE SET NULL`)
  - `status` (`VARCHAR(30)`, NOT NULL, DEFAULT `'active'`, INDEX) — nilai: `active`, `completed`, `revoked`
  - `progress_percent` (`DECIMAL(5, 2)`, NOT NULL, DEFAULT `0.00`)
  - `enrolled_at` (`TIMESTAMP`, NOT NULL, `useCurrent()`)
  - `completed_at` (`TIMESTAMP`, NULLABLE)
  - `created_at`, `updated_at` (`TIMESTAMP`, NULLABLE)
- **Unique Constraint:** `UNIQUE(user_id, course_id)` agar satu mahasiswa tidak terdaftar ganda di kursus yang sama.

#### 6. `learning_progress`
- **Kegunaan:** Melacak status selesai dan posisi detik terakhir tontonan setiap materi (`lessons`) per `enrollment` / pengguna.
- **Kolom:**
  - `id` (`BIGINT UNSIGNED`, PK, AI)
  - `user_id` (`BIGINT UNSIGNED`, NOT NULL, FK → `users.id`, `ON UPDATE CASCADE`, `ON DELETE CASCADE`)
  - `enrollment_id` (`BIGINT UNSIGNED`, NOT NULL, FK → `enrollments.id`, `ON UPDATE CASCADE`, `ON DELETE CASCADE`)
  - `lesson_id` (`BIGINT UNSIGNED`, NOT NULL, FK → `lessons.id`, `ON UPDATE CASCADE`, `ON DELETE CASCADE`)
  - `is_completed` (`BOOLEAN`, NOT NULL, DEFAULT `false`)
  - `last_watched_second` (`INT UNSIGNED`, NOT NULL, DEFAULT `0`)
  - `completed_at` (`TIMESTAMP`, NULLABLE)
  - `created_at`, `updated_at` (`TIMESTAMP`, NULLABLE)
- **Unique Constraint:** `UNIQUE(user_id, lesson_id)`.

---

### C. Kelompok Keranjang & Transaksi

#### 7. `carts`
- **Kegunaan:** Menyimpan wadah keranjang aktif per pengguna agar terisolasi antar akun.
- **Kolom:**
  - `id` (`BIGINT UNSIGNED`, PK, AI)
  - `user_id` (`BIGINT UNSIGNED`, NOT NULL, UNIQUE, FK → `users.id`, `ON UPDATE CASCADE`, `ON DELETE CASCADE`)
  - `created_at`, `updated_at` (`TIMESTAMP`, NULLABLE)

#### 8. `cart_items`
- **Kegunaan:** Menyimpan daftar kursus di dalam keranjang pengguna (menggantikan `AppService.cartItems`).
- **Kolom:**
  - `id` (`BIGINT UNSIGNED`, PK, AI)
  - `cart_id` (`BIGINT UNSIGNED`, NOT NULL, FK → `carts.id`, `ON UPDATE CASCADE`, `ON DELETE CASCADE`)
  - `course_id` (`BIGINT UNSIGNED`, NOT NULL, FK → `courses.id`, `ON UPDATE CASCADE`, `ON DELETE CASCADE`)
  - `created_at`, `updated_at` (`TIMESTAMP`, NULLABLE)
- **Unique Constraint:** `UNIQUE(cart_id, course_id)` untuk mencegah duplikasi kursus yang sama di keranjang.

#### 9. `orders`
- **Kegunaan:** Menyimpan header pesanan saat pengguna melakukan checkout dari `CartScreen` atau tombol `"Beli Kursus"` di `CourseDetailScreen`.
- **Kolom:**
  - `id` (`BIGINT UNSIGNED`, PK, AI)
  - `user_id` (`BIGINT UNSIGNED`, NOT NULL, FK → `users.id`, `ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
  - `order_code` (`VARCHAR(40)`, NOT NULL, UNIQUE)
  - `total_amount` (`DECIMAL(12, 2)`, NOT NULL)
  - `status` (`VARCHAR(30)`, NOT NULL, DEFAULT `'pending'`, INDEX) — nilai: `pending`, `paid`, `failed`, `cancelled`, `expired`
  - `notes` (`TEXT`, NULLABLE)
  - `created_at`, `updated_at` (`TIMESTAMP`, NULLABLE)

#### 10. `order_items`
- **Kegunaan:** Menyimpan rincian item kursus pada setiap pesanan beserta *snapshot* judul & harga saat transaksi terjadi.
- **Kolom:**
  - `id` (`BIGINT UNSIGNED`, PK, AI)
  - `order_id` (`BIGINT UNSIGNED`, NOT NULL, FK → `orders.id`, `ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
  - `course_id` (`BIGINT UNSIGNED`, NOT NULL, FK → `courses.id`, `ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
  - `course_title` (`VARCHAR(200)`, NOT NULL)
  - `price` (`DECIMAL(12, 2)`, NOT NULL)
  - `created_at`, `updated_at` (`TIMESTAMP`, NULLABLE)
- **Unique Constraint:** `UNIQUE(order_id, course_id)`.

#### 11. `payments`
- **Kegunaan:** Menyimpan riwayat dan status pembayaran atas suatu `order` dengan 5 metode sesuai `CheckoutScreen` (`bca`, `bsi`, `cod`, `qris`, `mandiri`).
- **Kolom:**
  - `id` (`BIGINT UNSIGNED`, PK, AI)
  - `order_id` (`BIGINT UNSIGNED`, NOT NULL, FK → `orders.id`, `ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
  - `user_id` (`BIGINT UNSIGNED`, NOT NULL, FK → `users.id`, `ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
  - `payment_reference` (`VARCHAR(100)`, NULLABLE, UNIQUE)
  - `payment_method` (`VARCHAR(30)`, NOT NULL, INDEX) — nilai: `bca`, `bsi`, `cod`, `qris`, `mandiri`
  - `amount` (`DECIMAL(12, 2)`, NOT NULL)
  - `status` (`VARCHAR(30)`, NOT NULL, DEFAULT `'pending'`, INDEX) — nilai: `pending`, `paid`, `failed`, `cancelled`, `expired`
  - `paid_at` (`TIMESTAMP`, NULLABLE)
  - `payload` (`JSON`, NULLABLE)
  - `created_at`, `updated_at` (`TIMESTAMP`, NULLABLE)

> **Aturan Perlindungan Riwayat Transaksi:** `orders`, `order_items`, `payments`, dan `enrollments` menggunakan `ON DELETE RESTRICT` terhadap `users` dan `courses` (tidak memakai cascade delete) agar riwayat keuangan dan enrollment tidak terhapus secara tidak sengaja.

---

### D. Kelompok Notifikasi

#### 12. `notifications`
- **Kegunaan:** Menyimpan daftar notifikasi untuk ditampilkan di `NotificationScreen` serta riwayat pengiriman notifikasi dari admin/sistem.
- **Kolom:**
  - `id` (`BIGINT UNSIGNED`, PK, AI)
  - `user_id` (`BIGINT UNSIGNED`, NULLABLE, FK → `users.id`, `ON UPDATE CASCADE`, `ON DELETE CASCADE`) — nullable untuk mendukung notifikasi broadcast global
  - `title` (`VARCHAR(180)`, NOT NULL)
  - `body` (`TEXT`, NOT NULL)
  - `type` (`VARCHAR(50)`, NOT NULL, DEFAULT `'general'`, INDEX) — nilai contoh: `general`, `payment`, `course`, `promo`
  - `data` (`JSON`, NULLABLE)
  - `is_read` (`BOOLEAN`, NOT NULL, DEFAULT `false`, INDEX)
  - `read_at` (`TIMESTAMP`, NULLABLE)
  - `sent_at` (`TIMESTAMP`, NULLABLE)
  - `created_at`, `updated_at` (`TIMESTAMP`, NULLABLE)
- **Index:** Composite index `(user_id, is_read, created_at)`.

#### 13. `device_tokens`
- **Kegunaan:** Menyimpan token perangkat FCM per pengguna untuk pengiriman push notification multi-perangkat.
- **Kolom:**
  - `id` (`BIGINT UNSIGNED`, PK, AI)
  - `user_id` (`BIGINT UNSIGNED`, NOT NULL, FK → `users.id`, `ON UPDATE CASCADE`, `ON DELETE CASCADE`)
  - `fcm_token` (`VARCHAR(255)`, NOT NULL, UNIQUE)
  - `platform` (`VARCHAR(20)`, NOT NULL, DEFAULT `'android'`) — nilai: `android`, `ios`, `web`
  - `device_name` (`VARCHAR(120)`, NULLABLE)
  - `is_active` (`BOOLEAN`, NOT NULL, DEFAULT `true`, INDEX)
  - `last_used_at` (`TIMESTAMP`, NULLABLE)
  - `created_at`, `updated_at` (`TIMESTAMP`, NULLABLE)

---

## 4. Kesesuaian Desain dengan Fitur Flutter & Tahap Berikutnya

| Komponen / Kebutuhan | Dukungan pada Struktur Database |
|---|---|
| **Firebase Authentication** | `users.firebase_uid` (unique, nullable), `users.password` (nullable untuk akun Google/OAuth), dan `users.email` (unique). |
| **REST API & Laravel Sanctum (Stage 05)** | Tabel `users` siap dipakai dengan trait `HasApiTokens`; `personal_access_tokens` akan ditambahkan saat Sanctum dipasang pada Stage 05. |
| **Katalog, Pencarian & Detail Kursus** | `categories` + `courses` (`price` & `original_price` dalam `DECIMAL(12,2)`, `is_popular`, `is_available`, `rating`, `review_count`, `student_count`) + `lessons` (`is_preview`). |
| **Keranjang, Checkout & Kursus Saya** | `carts` + `cart_items` → `orders` + `order_items` + `payments` → `enrollments`. |
| **Pemutar Video & Progres Belajar** | `lessons` (`video_url`, `duration_seconds`, `order_index`) + `learning_progress` (`is_completed`, `last_watched_second`) + `enrollments.progress_percent`. |
| **Dashboard Admin (Blade + AdminLTE)** | `users.role`, `courses.deleted_at`, status konsisten pada `orders` & `payments`, serta `notifications` untuk broadcast. |
| **Push Notification (FCM)** | `users.notification_enabled` + `device_tokens` + `notifications`. |

---

## 5. Fitur yang Belum Memiliki Dukungan Tabel Khusus (Karena Belum Ada di Aplikasi)

Berdasarkan audit kode aktual Flutter, fitur berikut sengaja **belum dibuatkan tabel khusus** agar tidak ada tabel mubazir (*over-engineering*):
1. **Ulasan / Rating Kursus oleh Siswa (`course_reviews`):** Halaman `CourseDetailScreen` hanya menampilkan angka ringkasan rating (`4.5 (1000k)`) tanpa halaman daftar/form komentar ulasan.
2. **Kuis, Tugas, dan Sertifikat (`quizzes`, `certificates`):** Belum terdapat UI kuis maupun sertifikat di `MyCoursesScreen` ataupun `CourseVideosScreen`.
3. **Kupon / Kode Promo (`coupons`):** Tidak ada kolom kode voucher pada `CartScreen` maupun `CheckoutScreen`.
4. **Pengiriman Fisik / Alamat / Ekspedisi (`shipping_addresses`):** Meskipun di `CheckoutScreen` terdapat opsi label `"Bayar di Tempat COD"`, produk Eduvia seluruhnya berupa kursus digital tanpa input alamat pengiriman maupun API ekspedisi.
5. **Wishlist / Favorit (`wishlists`):** Belum ada tombol bookmark/favorit pada kartu kursus.
