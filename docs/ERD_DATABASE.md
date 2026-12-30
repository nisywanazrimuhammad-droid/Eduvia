# Entity Relationship Diagram (ERD) — `eduvia_pengajar_db`

Database **MariaDB / MySQL** (`eduvia_pengajar_db`) terdiri atas **20 tabel domain utama** (ditambah 9 tabel infrastruktur Laravel/Sanctum: `migrations`, `sessions`, `cache`, `cache_locks`, `jobs`, `job_batches`, `failed_jobs`, `password_reset_tokens`, `personal_access_tokens`).

## 1. Diagram ERD (Mermaid)

```mermaid
erDiagram
    roles ||--o{ users : "memiliki role"
    users ||--o{ fcm_tokens : "memiliki perangkat"
    users ||--o| wallets : "memiliki dompet"
    users ||--o{ bank_accounts : "memiliki rekening"
    users ||--o{ notifications : "menerima notifikasi"
    users ||--o{ courses : "mengajar (instructor_id)"
    course_categories ||--o{ courses : "mengelompokkan"

    courses ||--o{ course_modules : "memiliki modul"
    courses ||--o{ schedules : "memiliki jadwal"
    users ||--o{ schedules : "mengajar (instructor_id)"

    courses ||--o{ enrollments : "diikuti"
    users ||--o{ enrollments : "mendaftar (student_id)"

    courses ||--o{ assignments : "memiliki tugas/kuis"
    assignments ||--o{ questions : "memiliki soal"
    assignments ||--o{ submissions : "dikumpulkan"
    users ||--o{ submissions : "mengirim (student_id)"

    courses ||--o{ discussions : "memiliki topik forum"
    users ||--o{ discussions : "bertanya / menjawab"
    discussions ||--o{ discussion_comments : "memiliki balasan"
    users ||--o{ discussion_comments : "berkomentar"

    users ||--o{ messages : "mengirim / menerima"
    courses |o--o{ messages : "konteks kelas (opsional)"

    users ||--o{ transactions : "melakukan transaksi"
    courses |o--o{ transactions : "pembelian kelas"
    bank_accounts |o--o{ transactions : "rekening penarikan"
    transactions ||--o| payments : "detail gateway"
    payments ||--o{ payment_logs : "log webhook"

    roles {
        bigint id PK
        varchar name UK
        varchar display_name
    }
    users {
        bigint id PK
        bigint role_id FK
        varchar firebase_uid UK
        varchar name
        varchar email UK
        varchar university
        decimal latitude
        decimal longitude
        tinyint is_verified
    }
    fcm_tokens {
        bigint id PK
        bigint user_id FK
        varchar token
        varchar token_hash UK
        varchar device_type
        tinyint is_active
    }
    course_categories {
        bigint id PK
        varchar name
        varchar slug UK
        varchar icon
    }
    courses {
        bigint id PK
        bigint instructor_id FK
        bigint category_id FK
        varchar code UK
        varchar title
        decimal price
        varchar status
        decimal latitude
        decimal longitude
    }
    course_modules {
        bigint id PK
        bigint course_id FK
        varchar title
        varchar type
        varchar file_url
        int sort_order
    }
    schedules {
        bigint id PK
        bigint course_id FK
        bigint instructor_id FK
        varchar title
        varchar day_of_week
        time start_time
        time end_time
        tinyint is_offline
        decimal latitude
        decimal longitude
    }
    enrollments {
        bigint id PK
        bigint course_id FK
        bigint student_id FK
        tinyint progress_percent
        int completed_modules
        varchar status
        varchar certificate_code
    }
    assignments {
        bigint id PK
        bigint course_id FK
        varchar title
        varchar type
        datetime deadline
        int max_points
    }
    questions {
        bigint id PK
        bigint assignment_id FK
        text question_text
        varchar type
        longtext options_json
        tinyint correct_answer_index
        int points
    }
    submissions {
        bigint id PK
        bigint assignment_id FK
        bigint student_id FK
        int grade
        tinyint is_submitted
        tinyint is_graded
    }
    discussions {
        bigint id PK
        bigint course_id FK
        bigint user_id FK
        bigint answered_by FK
        varchar question_title
        tinyint is_answered
        int likes_count
    }
    discussion_comments {
        bigint id PK
        bigint discussion_id FK
        bigint user_id FK
        text body
    }
    messages {
        bigint id PK
        bigint sender_id FK
        bigint receiver_id FK
        bigint course_id FK
        text body
        tinyint is_read
    }
    notifications {
        bigint id PK
        bigint user_id FK
        varchar title
        varchar category
        longtext data_json
        tinyint is_read
    }
    wallets {
        bigint id PK
        bigint user_id FK
        decimal balance
        decimal monthly_income
    }
    bank_accounts {
        bigint id PK
        bigint user_id FK
        varchar bank_name
        varchar account_number
        varchar account_holder
        varchar account_type
        tinyint is_primary
    }
    transactions {
        bigint id PK
        bigint user_id FK
        bigint course_id FK
        bigint bank_account_id FK
        varchar order_code UK
        varchar type
        decimal amount
        varchar status
    }
    payments {
        bigint id PK
        bigint transaction_id FK
        varchar gateway
        varchar payment_method
        varchar snap_token
        varchar gateway_status
    }
    payment_logs {
        bigint id PK
        bigint payment_id FK
        varchar event_type
        varchar status_code
        longtext payload_json
    }
```

---

## 2. Daftar Tabel Domain & Relasi Kunci

| No | Tabel | Primary Key | Foreign Key & Referensi | Fungsi Utama |
|---|---|---|---|---|
| 1 | `roles` | `id` | — | Menyimpan peran (`admin`, `instructor`, `student`). |
| 2 | `users` | `id` | `role_id -> roles.id` | Profil pengajar/siswa/admin, `firebase_uid`, lokasi GPS, preferensi notifikasi. |
| 3 | `fcm_tokens` | `id` | `user_id -> users.id` | Token perangkat FCM Android/iOS/Web (terindeks via `token_hash` SHA-256). |
| 4 | `course_categories` | `id` | — | Kategori kursus (`Pemrograman Mobile`, `UI/UX Design`, dll). |
| 5 | `courses` | `id` | `instructor_id -> users.id`, `category_id -> course_categories.id` | Katalog kelas, harga, status (`active`, `draft`, `archived`), dan koordinat lokasi. |
| 6 | `course_modules` | `id` | `course_id -> courses.id` | Materi pembelajaran (`video`, `pdf`, `article`, `quiz`) berurutan via `sort_order`. |
| 7 | `schedules` | `id` | `course_id -> courses.id`, `instructor_id -> users.id` | Jadwal mengajar harian, jam mulai/selesai, mode online/tatap muka, koordinat. |
| 8 | `enrollments` | `id` | `course_id -> courses.id`, `student_id -> users.id` | Kepesertaan siswa, progres belajar (`progress_percent`), kode sertifikat. |
| 9 | `assignments` | `id` | `course_id -> courses.id` | Tugas, kuis, dan ujian dengan tenggat & bobot nilai maksimal. |
| 10 | `questions` | `id` | `assignment_id -> assignments.id` | Bank soal (`multiple_choice`, `essay`, `true_false`) milik assignment. |
| 11 | `submissions` | `id` | `assignment_id -> assignments.id`, `student_id -> users.id` | Pengumpulan jawaban siswa serta nilai dan feedback pengajar. |
| 12 | `discussions` | `id` | `course_id -> courses.id`, `user_id -> users.id`, `answered_by -> users.id` | Topik tanya jawab forum kelas dan jawaban resmi pengajar. |
| 13 | `discussion_comments` | `id` | `discussion_id -> discussions.id`, `user_id -> users.id` | Komentar balasan dalam thread diskusi. |
| 14 | `messages` | `id` | `sender_id -> users.id`, `receiver_id -> users.id`, `course_id -> courses.id` | Pesan langsung (chat) antar pengajar dan siswa. |
| 15 | `notifications` | `id` | `user_id -> users.id` | Histori notifikasi in-app beserta payload JSON deep-link. |
| 16 | `wallets` | `id` | `user_id -> users.id` | Saldo dompet aktif (`balance`) dan pendapatan bulanan (`monthly_income`). |
| 17 | `bank_accounts` | `id` | `user_id -> users.id` | Rekening bank / e-wallet pengajar untuk pencairan saldo. |
| 18 | `transactions` | `id` | `user_id -> users.id`, `course_id -> courses.id`, `bank_account_id -> bank_accounts.id` | Catatan transaksi (`course_purchase`, `instructor_income`, `withdrawal`). |
| 19 | `payments` | `id` | `transaction_id -> transactions.id` | Metadata transaksi gateway pembayaran (`snap_token`, `payment_url`, `gateway_status`). |
| 20 | `payment_logs` | `id` | `payment_id -> payments.id` | Audit log webhook/callback gateway pembayaran. |
