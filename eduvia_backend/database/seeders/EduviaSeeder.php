<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Course;
use Illuminate\Database\Seeder;

class EduviaSeeder extends Seeder
{
    /**
     * Seed initial categories and courses referenced directly from Flutter
     * (lib/models/course_model.dart & ExploreCatalogScreen).
     * Idempotent via updateOrCreate; does not truncate or delete existing data.
     * Lessons table is intentionally left empty until real learning materials exist.
     */
    public function run(): void
    {
        $categories = [
            [
                'name' => 'Programming',
                'slug' => 'programming',
                'icon' => 'code_rounded',
                'is_active' => true,
            ],
            [
                'name' => 'Design',
                'slug' => 'design',
                'icon' => 'palette_outlined',
                'is_active' => true,
            ],
            [
                'name' => 'Basis Data',
                'slug' => 'basis-data',
                'icon' => 'storage_rounded',
                'is_active' => true,
            ],
            [
                'name' => 'Language',
                'slug' => 'language',
                'icon' => 'translate_rounded',
                'is_active' => true,
            ],
            [
                'name' => 'Lainnya',
                'slug' => 'lainnya',
                'icon' => 'settings_outlined',
                'is_active' => true,
            ],
        ];

        $categoryMap = [];
        foreach ($categories as $categoryData) {
            $category = Category::updateOrCreate(
                ['slug' => $categoryData['slug']],
                $categoryData
            );
            $categoryMap[$category->name] = $category->id;
        }

        // Exact 11 courses from Flutter lib/models/course_model.dart (Course.allCourses)
        // Popular courses from Course.popularCourses: index 0, 1, 3, 6, 2
        $courses = [
            // --- Kategori Programming ---
            [
                'category_name' => 'Programming',
                'title' => 'Pemrograman Mobile',
                'slug' => 'pemrograman-mobile',
                'instructor' => 'Oleh Buk Ananda',
                'summary' => 'Kuasai pembuatan aplikasi Android & iOS dari nol menggunakan Flutter dan Dart.',
                'description' => 'Kuasai pembuatan aplikasi Android & iOS dari nol menggunakan Flutter dan Dart. Pelajari widget, state management, REST API, hingga publikasi ke Play Store.',
                'price' => 199000.00,
                'original_price' => 299000.00,
                'rating' => 4.50,
                'review_count' => 1100,
                'student_count' => 1200,
                'thumbnail' => 'assets/images/course_flutter.png',
                'tag' => 'Populer',
                'updated_label' => 'Update 20 Oktober',
                'is_popular' => true,
                'is_available' => true,
            ],
            [
                'category_name' => 'Programming',
                'title' => 'Pemrograman Web',
                'slug' => 'pemrograman-web',
                'instructor' => 'Oleh Pak Ikhwan',
                'summary' => 'Kuasai pembuatan aplikasi web modern menggunakan Laravel, PHP, dan JavaScript.',
                'description' => 'Kuasai pembuatan aplikasi web modern dari nol menggunakan Laravel, PHP, dan modern JavaScript. Pelajari routing, MVC, Blade, database MySQL, dan autentikasi.',
                'price' => 99000.00,
                'original_price' => 299000.00,
                'rating' => 4.50,
                'review_count' => 1100,
                'student_count' => 950,
                'thumbnail' => 'assets/images/course_web.png',
                'tag' => 'Populer',
                'updated_label' => 'Update 20 Oktober',
                'is_popular' => true,
                'is_available' => true,
            ],
            [
                'category_name' => 'Programming',
                'title' => 'Pemrograman Python',
                'slug' => 'pemrograman-python',
                'instructor' => 'Oleh Buk Annisa',
                'summary' => 'Pelajari sintaks dasar Python, OOP, otomatisasi skrip, dan pengolahan data.',
                'description' => 'Pelajari sintaks dasar Python, struktur data, pemrograman berorientasi objek (OOP), otomatisasi skrip, hingga pengolahan data praktis.',
                'price' => 199000.00,
                'original_price' => 299000.00,
                'rating' => 4.50,
                'review_count' => 1100,
                'student_count' => 1100,
                'thumbnail' => 'assets/images/course_python.png',
                'tag' => 'Populer',
                'updated_label' => 'Update 20 Oktober',
                'is_popular' => true,
                'is_available' => true,
            ],

            // --- Kategori Design ---
            [
                'category_name' => 'Design',
                'title' => 'Belajar Desain UI / UX',
                'slug' => 'belajar-desain-ui-ux',
                'instructor' => 'Oleh Buk Ananda',
                'summary' => 'Eksplorasi perancangan antarmuka modern, wireframing, dan prototyping di Figma.',
                'description' => 'Eksplorasi perancangan antarmuka aplikasi modern, user research, wireframing, interactive prototyping di Figma, dan design system.',
                'price' => 299000.00,
                'original_price' => 299000.00,
                'rating' => 4.50,
                'review_count' => 1100,
                'student_count' => 1400,
                'thumbnail' => 'assets/images/course_uiux.png',
                'tag' => 'Populer',
                'updated_label' => 'Update 20 Oktober',
                'is_popular' => true,
                'is_available' => false,
            ],
            [
                'category_name' => 'Design',
                'title' => 'Belajar Canva',
                'slug' => 'belajar-canva',
                'instructor' => 'Oleh Buk Ani',
                'summary' => 'Membuat konten visual profesional, banner promosi, dan branding di Canva.',
                'description' => 'Membuat konten visual profesional, banner promosi media sosial, presentasi kreatif, dan materi branding menggunakan Canva.',
                'price' => 179000.00,
                'original_price' => 299000.00,
                'rating' => 4.90,
                'review_count' => 2900,
                'student_count' => 3100,
                'thumbnail' => 'assets/images/course_canva.png',
                'tag' => 'Populer',
                'updated_label' => 'Update 20 Oktober',
                'is_popular' => false,
                'is_available' => false,
            ],
            [
                'category_name' => 'Design',
                'title' => 'Belajar pinterest',
                'slug' => 'belajar-pinterest',
                'instructor' => 'Oleh Buk Aulia',
                'summary' => 'Strategi kurasi visual dan membangun audiens kreatif di Pinterest.',
                'description' => 'Strategi kurasi visual, optimasi pin, dan membangun audiens serta inspirasi desain kreatif melalui platform Pinterest.',
                'price' => 109000.00,
                'original_price' => 299000.00,
                'rating' => 4.50,
                'review_count' => 1000,
                'student_count' => 820,
                'thumbnail' => 'assets/images/course_pinterest.png',
                'tag' => 'Populer',
                'updated_label' => 'Update 20 Oktober',
                'is_popular' => false,
                'is_available' => false,
            ],

            // --- Kategori Basis Data ---
            [
                'category_name' => 'Basis Data',
                'title' => 'Belajar Basis Data SQL',
                'slug' => 'belajar-basis-data-sql',
                'instructor' => 'Oleh Pak Faki',
                'summary' => 'Kuasai DDL, DML, indexing, relasi tabel, subquery, dan manajemen SQL.',
                'description' => 'Kuasai DDL, DML, indexing, relasi tabel, subquery, join kompleks, dan manajemen basis data relasional MySQL/PostgreSQL.',
                'price' => 119000.00,
                'original_price' => 299000.00,
                'rating' => 4.80,
                'review_count' => 1800,
                'student_count' => 2100,
                'thumbnail' => 'assets/images/course_sql.png',
                'tag' => 'Populer',
                'updated_label' => 'Update 20 Oktober',
                'is_popular' => true,
                'is_available' => false,
            ],
            [
                'category_name' => 'Basis Data',
                'title' => 'Relational Database',
                'slug' => 'relational-database',
                'instructor' => 'Oleh Pak Ari',
                'summary' => 'Prinsip normalisasi basis data (1NF-3NF), ERD design, dan ACID properties.',
                'description' => 'Prinsip normalisasi basis data (1NF-3NF), ERD design, ACID properties, dan integritas data enterprise.',
                'price' => 129000.00,
                'original_price' => 299000.00,
                'rating' => 4.00,
                'review_count' => 900,
                'student_count' => 760,
                'thumbnail' => 'assets/images/course_relational.png',
                'tag' => 'Populer',
                'updated_label' => 'Update 20 Oktober',
                'is_popular' => false,
                'is_available' => false,
            ],
            [
                'category_name' => 'Basis Data',
                'title' => 'Document Database',
                'slug' => 'document-database',
                'instructor' => 'Oleh Pak Riski',
                'summary' => 'Pengembangan NoSQL modern menggunakan MongoDB dan model dokumen JSON/BSON.',
                'description' => 'Pengembangan NoSQL modern menggunakan MongoDB, model dokumen JSON/BSON, replikasi, dan agregasi data terdistribusi.',
                'price' => 109000.00,
                'original_price' => 299000.00,
                'rating' => 4.50,
                'review_count' => 1100,
                'student_count' => 980,
                'thumbnail' => 'assets/images/course_document_db.png',
                'tag' => 'Populer',
                'updated_label' => 'Update 20 Oktober',
                'is_popular' => false,
                'is_available' => false,
            ],

            // --- Kategori Language ---
            [
                'category_name' => 'Language',
                'title' => 'Bahasa Inggris 1',
                'slug' => 'bahasa-inggris-1',
                'instructor' => 'Oleh Buk Rania',
                'summary' => 'Fondasi tata bahasa Inggris, conversation sehari-hari, dan kosakata teknologi.',
                'description' => 'Fondasi tata bahasa Inggris, conversation sehari-hari, kosakata teknologi, dan latihan listening terpandu.',
                'price' => 229000.00,
                'original_price' => 299000.00,
                'rating' => 4.80,
                'review_count' => 1800,
                'student_count' => 2400,
                'thumbnail' => 'assets/images/course_english1.png',
                'tag' => 'Populer',
                'updated_label' => 'Update 20 Oktober',
                'is_popular' => false,
                'is_available' => false,
            ],
            [
                'category_name' => 'Language',
                'title' => 'Bahasa Inggris 2',
                'slug' => 'bahasa-inggris-2',
                'instructor' => 'Oleh Buk Rania',
                'summary' => 'Tingkat lanjutan untuk interview kerja internasional dan presentasi profesional.',
                'description' => 'Tingkat lanjutan untuk interview kerja internasional, penulisan technical email, dan presentasi profesional bahasa Inggris.',
                'price' => 329000.00,
                'original_price' => 299000.00,
                'rating' => 4.80,
                'review_count' => 1800,
                'student_count' => 1900,
                'thumbnail' => 'assets/images/course_english2.png',
                'tag' => 'Populer',
                'updated_label' => 'Update 20 Oktober',
                'is_popular' => false,
                'is_available' => false,
            ],
        ];

        foreach ($courses as $courseData) {
            $categoryId = $categoryMap[$courseData['category_name']];
            unset($courseData['category_name']);
            $courseData['category_id'] = $categoryId;

            Course::updateOrCreate(
                ['slug' => $courseData['slug']],
                $courseData
            );
        }
    }
}
