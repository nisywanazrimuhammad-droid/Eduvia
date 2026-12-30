# DOKUMENTASI REST API — EDUVIA (v1)

**Tanggal:** 17 Desember 2026  
**Backend:** Laravel `12.77.0` + Laravel Sanctum `v4.5.0`  
**Database:** MariaDB `10.4.32` (`eduvia_db`)

---

## 1. Base URL API

- **Lokal (Development):** `http://127.0.0.1:8000/api/v1`
- **Emulator Android (untuk integrasi Flutter tahap berikutnya):** `http://10.0.2.2:8000/api/v1`
- **Header Wajib di Semua Request:**
  - `Accept: application/json`
  - `Content-Type: application/json` *(untuk `POST` / `PUT`)*
  - `Authorization: Bearer <sanctum_token>` *(untuk endpoint terlindungi)*

---

## 2. Cara Menjalankan Backend Lokal

1. Buka **XAMPP Control Panel** dan nyalakan modul **MySQL** (`127.0.0.1:3306`).
2. Masuk ke folder backend:
   ```powershell
   cd D:\EDUVIA_UAS\eduvia_backend
   ```
3. Jalankan server pengembangan Laravel:
   ```powershell
   php artisan serve --host=127.0.0.1 --port=8000
   ```
   *(Untuk pengujian dari emulator Android pada jaringan lokal, dapat memakai `--host=0.0.0.0 --port=8000`)*
4. Untuk menjalankan seluruh pengujian otomatis secara terisolasi (SQLite `:memory:` tanpa menyentuh `eduvia_db`):
   ```powershell
   php artisan test
   ```

---

## 3. Mekanisme Autentikasi yang Tersedia & Persiapan Integrasi Firebase

### A. Status Saat Ini (Laravel Sanctum)
- Seluruh endpoint terlindungi menggunakan guard **`auth:sanctum`** + middleware **`active`** (`EnsureUserIsActive` memastikan `users.is_active == true`) serta rate limiter (`throttle:api` = 60 req/menit; `throttle:api-orders` = 15 req/menit).
- Token API disimpan ter-hash di tabel `personal_access_tokens` dan diterbitkan melalui `$user->createToken(...)`.
- Tersedia endpoint fondasi autentikasi:
  - `GET /api/v1/auth/me` — Mengambil profil pengguna aktif berdasarkan Bearer token.
  - `POST /api/v1/auth/logout` — Mencabut token Sanctum yang sedang dipakai.
- **Catatan Penting:** Pada Stage 05 sengaja **tidak disediakan endpoint login palsu** tanpa verifikasi identitas. Di environment pengujian (`APP_ENV=testing`), autentikasi disimulasikan secara aman menggunakan `Sanctum::actingAs($user)` atau token test di SQLite `:memory:`.

### B. Persiapan Alur Integrasi Firebase Authentication (Stage 06+)
Pada tahap integrasi Firebase nanti, alur yang akan dihubungkan tanpa mengubah fondasi Sanctum ini adalah:
1. Aplikasi Flutter melakukan login/registrasi lewat **Firebase Authentication** (Email/Password atau Google Sign-In) dan memperoleh **Firebase ID Token** (JWT).
2. Flutter mengirim Firebase ID Token tersebut (beserta data mahasiswa `nim`, `fakultas`, `jurusan` saat registrasi pertama) ke endpoint `POST /api/v1/auth/firebase` (akan dibuat di Stage 06).
3. Laravel memverifikasi tanda tangan kriptografis Firebase ID Token menggunakan Firebase Admin SDK / kunci publik Google, mengekstrak `firebase_uid` dan `email`.
4. Laravel melakukan sinkronisasi ke tabel `users` berdasarkan `firebase_uid` / `email`, lalu menerbitkan **Sanctum Bearer Token** untuk dipakai di seluruh endpoint `/api/v1/*`.

---

## 4. Ringkasan Daftar Endpoint (`/api/v1`)

| Kategori | Method | Endpoint | Akses | Fungsi |
|---|---|---|---|---|
| **Auth** | `GET` | `/auth/me` | Terlindungi (`auth:sanctum`) | Ambil data user aktif |
| **Auth** | `POST` | `/auth/logout` | Terlindungi (`auth:sanctum`) | Cabut token Sanctum aktif |
| **Katalog** | `GET` | `/categories` | Publik | Daftar kategori aktif |
| **Katalog** | `GET` | `/courses` | Publik | Daftar kursus (filter, sort, pagination) |
| **Katalog** | `GET` | `/courses/search` | Publik | Pencarian kursus (`q` / `search`, filter, sort) |
| **Katalog** | `GET` | `/courses/{id}` | Publik | Detail kursus + preview lessons |
| **Materi** | `GET` | `/courses/{id}/lessons` | Terlindungi (`auth:sanctum`) | Daftar materi kursus (wajib enrolled untuk kursus berbayar) |
| **Materi** | `GET` | `/lessons/{id}` | Terlindungi (`auth:sanctum`) | Detail 1 materi (wajib enrolled jika bukan preview & berbayar) |
| **Keranjang** | `GET` | `/cart` | Terlindungi (`auth:sanctum`) | Lihat keranjang milik sendiri |
| **Keranjang** | `POST` | `/cart/items` | Terlindungi (`auth:sanctum`) | Tambah kursus ke keranjang |
| **Keranjang** | `PUT` | `/cart/items/{id}` | Terlindungi (`auth:sanctum`) | Ganti kursus pada item keranjang milik sendiri |
| **Keranjang** | `DELETE` | `/cart/items/{id}` | Terlindungi (`auth:sanctum`) | Hapus item keranjang milik sendiri |
| **Pesanan** | `POST` | `/orders` | Terlindungi (`auth:sanctum`) | Buat pesanan (harga dihitung di backend, status `pending`) |
| **Pesanan** | `GET` | `/orders` | Terlindungi (`auth:sanctum`) | Riwayat pesanan milik sendiri (paginated) |
| **Pesanan** | `GET` | `/orders/{id}` | Terlindungi (`auth:sanctum`) | Detail pesanan milik sendiri |
| **Kursus Saya** | `GET` | `/my-courses` | Terlindungi (`auth:sanctum`) | Daftar enrollment milik sendiri (paginated) |
| **Kursus Saya** | `GET` | `/my-courses/{id}` | Terlindungi (`auth:sanctum`) | Detail enrollment & progres belajar |
| **Progres** | `GET` | `/lessons/{id}/progress` | Terlindungi (`auth:sanctum`) | Lihat progres 1 materi milik sendiri |
| **Progres** | `POST` | `/lessons/{id}/progress` | Terlindungi (`auth:sanctum`) | Simpan progres tonton/selesai materi |
| **Notifikasi** | `GET` | `/notifications` | Terlindungi (`auth:sanctum`) | Daftar notifikasi milik sendiri (paginated) |
| **Notifikasi** | `PUT` | `/notifications/{id}/read` | Terlindungi (`auth:sanctum`) | Tandai notifikasi sebagai sudah dibaca |

---

## 5. Detail Request, Response, dan Status Code

### Format Error Standar (Semua Endpoint)
- `401 Unauthorized`: Token tidak ada / tidak valid.
- `403 Forbidden`: Akun nonaktif atau mencoba mengakses data milik pengguna lain / materi berbayar sebelum enrollment.
- `404 Not Found`: ID data atau endpoint tidak ditemukan.
- `409 Conflict`: Duplikasi item di keranjang atau pesanan pending yang sama sudah ada.
- `422 Unprocessable Entity`: Validasi input gagal atau kursus belum tersedia (`is_available = false`).
- `429 Too Many Requests`: Melebihi batas rate limit.

```json
{
  "success": false,
  "message": "Data yang dikirim tidak valid.",
  "errors": {
    "course_id": ["The selected course id is invalid."]
  }
}
```

---

### A. Kategori & Kursus (Publik)

#### 1. `GET /api/v1/categories`
- **Response (`200 OK`):**
```json
{
  "success": true,
  "message": "Daftar kategori berhasil diambil.",
  "data": [
    {
      "id": 1,
      "name": "Programming",
      "slug": "programming",
      "icon": "code_rounded",
      "is_active": true,
      "courses_count": 3
    }
  ]
}
```

#### 2. `GET /api/v1/courses` & `GET /api/v1/courses/search`
- **Query Parameter Opsional:**
  - `category`: slug atau nama kategori (mis. `programming`, `Design`, `Semua`)
  - `category_id`: integer ID kategori
  - `q` / `search`: kata kunci judul, instruktur, atau deskripsi
  - `is_popular`: `1` atau `0`
  - `is_available`: `1` atau `0`
  - `sort`: `latest` | `popular` | `price_asc` | `price_desc` | `rating_desc`
  - `per_page`: `1`–`50` (default `10`), `page`: nomor halaman
- **Response (`200 OK`):**
```json
{
  "success": true,
  "message": "Daftar kursus berhasil diambil.",
  "data": [
    {
      "id": 2,
      "category_id": 1,
      "category": {
        "id": 1,
        "name": "Programming",
        "slug": "programming",
        "icon": "code_rounded",
        "is_active": true
      },
      "title": "Pemrograman Mobile",
      "slug": "pemrograman-mobile",
      "instructor": "Oleh Buk Ananda",
      "summary": "Kuasai pembuatan aplikasi Android & iOS dari nol menggunakan Flutter dan Dart.",
      "description": "Kuasai pembuatan aplikasi Android & iOS dari nol menggunakan Flutter dan Dart. Pelajari widget, state management, REST API, hingga publikasi ke Play Store.",
      "price": 199000,
      "price_formatted": "Rp. 199.000",
      "original_price": 299000,
      "original_price_formatted": "Rp. 299.000",
      "rating": 4.5,
      "review_count": 1100,
      "student_count": 1200,
      "thumbnail": "assets/images/course_flutter.png",
      "tag": "Populer",
      "updated_label": "Update 20 Oktober",
      "is_popular": true,
      "is_available": true,
      "lessons_count": 0
    }
  ],
  "meta": {
    "current_page": 1,
    "last_page": 2,
    "per_page": 10,
    "total": 11
  }
}
```

#### 3. `GET /api/v1/courses/{id}`
- **Response (`200 OK`):** Mengembalikan objek `Course` lengkap beserta `category`, `lessons_count`, dan `preview_lessons` (hanya lesson dengan `is_preview = true` dan `is_published = true`).
- **Response (`404 Not Found`):** Jika ID kursus tidak ditemukan.

---

### B. Materi Pembelajaran (Terlindungi)

#### 4. `GET /api/v1/courses/{id}/lessons`
- **Aturan:** Jika `course.price > 0`, pengguna wajib memiliki `Enrollment` berstatus `active` atau `completed`. Jika tidak, mengembalikan `403 Forbidden`.
- **Response (`200 OK`):**
```json
{
  "success": true,
  "message": "Daftar materi pembelajaran berhasil diambil.",
  "data": [
    {
      "id": 1,
      "course_id": 2,
      "title": "Pengenalan Flutter",
      "description": "Materi dasar",
      "video_url": "https://example.test/video1.mp4",
      "thumbnail": null,
      "duration_seconds": 600,
      "order_index": 1,
      "is_preview": true,
      "is_published": true
    }
  ]
}
```

#### 5. `GET /api/v1/lessons/{id}`
- **Aturan:** Jika `lesson.is_preview == false` dan `course.price > 0`, wajib memiliki `Enrollment` aktif (`403 Forbidden` jika tidak).

---

### C. Keranjang Belanja (Terlindungi)

#### 6. `GET /api/v1/cart`
- **Response (`200 OK`):**
```json
{
  "success": true,
  "message": "Keranjang belanja berhasil diambil.",
  "data": {
    "id": 1,
    "user_id": 1,
    "items_count": 1,
    "total_amount": 199000,
    "total_amount_formatted": "Rp. 199.000",
    "items": [
      {
        "id": 1,
        "cart_id": 1,
        "course_id": 2,
        "course": { "id": 2, "title": "Pemrograman Mobile", "price": 199000 },
        "created_at": "2026-12-17T13:55:00+00:00"
      }
    ]
  }
}
```

#### 7. `POST /api/v1/cart/items`
- **Request JSON:**
```json
{
  "course_id": 2
}
```
- **Status Code:** `201 Created` (berhasil), `409 Conflict` (sudah di keranjang), `422 Unprocessable Entity` (kursus belum tersedia / sudah dimiliki).

#### 8. `PUT /api/v1/cart/items/{id}`
- **Request JSON:**
```json
{
  "course_id": 3
}
```
- **Status Code:** `200 OK`, `403 Forbidden` (bukan milik user), `404 Not Found`.

#### 9. `DELETE /api/v1/cart/items/{id}`
- **Status Code:** `200 OK`, `403 Forbidden` (bukan milik user), `404 Not Found`.

---

### D. Pesanan (Terlindungi)

#### 10. `POST /api/v1/orders`
- **Request JSON (pilih kursus langsung atau dari keranjang):**
```json
{
  "course_ids": [2],
  "payment_method": "qris",
  "notes": "Pembelian kelas Flutter"
}
```
atau:
```json
{
  "from_cart": true,
  "payment_method": "bca"
}
```
- **Catatan Keamanan:**
  - `total_amount` dan `price` item **selalu dihitung dari database (`courses.price`)**, bukan dari request client.
  - Pesanan dan pembayaran awal selalu berstatus **`pending`** (belum dibayar sampai ada konfirmasi pembayaran valid).
  - Mencegah pesanan ganda: jika terdapat pesanan `pending` dengan kombinasi `course_ids` yang sama persis, server mengembalikan `409 Conflict`.
- **Response (`201 Created`):**
```json
{
  "success": true,
  "message": "Pesanan berhasil dibuat dengan status menunggu pembayaran.",
  "data": {
    "id": 1,
    "user_id": 1,
    "order_code": "EDV-20261217-AB12CD",
    "total_amount": 199000,
    "total_amount_formatted": "Rp. 199.000",
    "status": "pending",
    "notes": "Pembelian kelas Flutter",
    "items": [
      {
        "id": 1,
        "order_id": 1,
        "course_id": 2,
        "course_title": "Pemrograman Mobile",
        "price": 199000,
        "price_formatted": "Rp. 199.000"
      }
    ],
    "payments": [
      {
        "id": 1,
        "order_id": 1,
        "payment_reference": "PAY-20261217-XYZ98765",
        "payment_method": "qris",
        "amount": 199000,
        "amount_formatted": "Rp. 199.000",
        "status": "pending",
        "paid_at": null
      }
    ],
    "created_at": "2026-12-17T13:55:00+00:00"
  }
}
```

#### 11. `GET /api/v1/orders` & `GET /api/v1/orders/{id}`
- Mengembalikan riwayat/detail pesanan milik user aktif (`403 Forbidden` jika mengakses pesanan user lain).

---

### E. Enrollment & Progres Pembelajaran (Terlindungi)

#### 12. `GET /api/v1/my-courses` & `GET /api/v1/my-courses/{id}`
- Mengembalikan daftar kursus (`Enrollment`) yang dimiliki pengguna aktif (`403 Forbidden` jika mengakses enrollment user lain).

#### 13. `GET /api/v1/lessons/{id}/progress`
- Mengembalikan progres belajar user pada lesson `{id}` (`403 Forbidden` jika belum enrolled).

#### 14. `POST /api/v1/lessons/{id}/progress`
- **Request JSON:**
```json
{
  "is_completed": true,
  "last_watched_second": 320
}
```
- **Response (`200 OK`):** Mengembalikan objek `progress` dan `enrollment` (dengan `progress_percent` terhitung otomatis dan berubah ke `completed` saat 100%).

---

### F. Notifikasi (Terlindungi)

#### 15. `GET /api/v1/notifications`
- Mengembalikan daftar notifikasi milik pengguna aktif (paginated).

#### 16. `PUT /api/v1/notifications/{id}/read`
- Menandai notifikasi milik user sebagai sudah dibaca (`is_read = true`, `read_at` terisi; `403 Forbidden` jika milik user lain).

---

### G. Auth Foundation (Terlindungi)

#### 17. `GET /api/v1/auth/me`
- Mengembalikan profil pengguna terautentikasi (`UserResource`).

#### 18. `POST /api/v1/auth/logout`
- Mencabut token Sanctum yang sedang digunakan.
