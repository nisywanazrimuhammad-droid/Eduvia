import 'package:flutter/material.dart';

/// Model data Kursus terpusat aplikasi EDUVIA
class Course {
  final String id;
  final String title;
  final String instructor;
  final double rating;
  final String reviewText;
  final int reviewCount;
  final int price;
  final String priceFormatted;
  final String category;
  final String assetImage;
  final String description;
  final int studentCount;
  final int originalPrice;
  final String updateDate;
  final String tag;
  final Color fallbackColor;
  final IconData fallbackIcon;

  const Course({
    required this.id,
    required this.title,
    required this.instructor,
    required this.rating,
    required this.reviewCount,
    required this.price,
    String? reviewText,
    String? priceFormatted,
    required this.category,
    String? assetImage,
    this.description =
        'Tingkatkan keahlian praktis dan portofolio kamu lewat materi terstruktur, studi kasus industri, dan proyek nyata.',
    this.studentCount = 800,
    this.originalPrice = 299000,
    this.updateDate = 'Update 20 Oktober',
    this.tag = 'Populer',
    this.fallbackColor = const Color(0xFFE2F8FB),
    this.fallbackIcon = Icons.code_rounded,
  })  : reviewText = reviewText ?? '(${reviewCount}k)',
        priceFormatted = priceFormatted ?? 'Rp. $price',
        assetImage = assetImage ?? 'assets/images/course_flutter.png';

  bool get isProgramming => category.toLowerCase() == 'programming';

  /// Daftar seluruh 11 kursus sesuai spesifikasi Figma
  static const List<Course> allCourses = [
    // --- Kategori Programming ---
    Course(
      id: 'prog-1',
      title: 'Pemrograman Mobile',
      instructor: 'Oleh Buk Ananda',
      rating: 4.5,
      reviewText: '(1100k)',
      reviewCount: 1100,
      price: 199000,
      priceFormatted: 'Rp. 199.000',
      category: 'Programming',
      assetImage: 'assets/images/course_flutter.png',
      description:
          'Kuasai pembuatan aplikasi Android & iOS dari nol menggunakan Flutter dan Dart. Pelajari widget, state management, REST API, hingga publikasi ke Play Store.',
      studentCount: 1200,
      fallbackColor: Color(0xFFE0F2FE),
      fallbackIcon: Icons.phone_android_rounded,
    ),
    Course(
      id: 'prog-2',
      title: 'Pemrograman Web',
      instructor: 'Oleh Pak Ikhwan',
      rating: 4.5,
      reviewText: '(1100k)',
      reviewCount: 1100,
      price: 99000,
      priceFormatted: 'Rp. 99.000',
      category: 'Programming',
      assetImage: 'assets/images/course_web.png',
      description:
          'Kuasai pembuatan aplikasi web modern dari nol menggunakan Laravel, PHP, dan modern JavaScript. Pelajari routing, MVC, Blade, database MySQL, dan autentikasi.',
      studentCount: 950,
      fallbackColor: Color(0xFFFEF3C7),
      fallbackIcon: Icons.language_rounded,
    ),
    Course(
      id: 'prog-3',
      title: 'Pemrograman Python',
      instructor: 'Oleh Buk Annisa',
      rating: 4.5,
      reviewText: '(1100k)',
      reviewCount: 1100,
      price: 199000,
      priceFormatted: 'Rp. 199.000',
      category: 'Programming',
      assetImage: 'assets/images/course_python.png',
      description:
          'Pelajari sintaks dasar Python, struktur data, pemrograman berorientasi objek (OOP), otomatisasi skrip, hingga pengolahan data praktis.',
      studentCount: 1100,
      fallbackColor: Color(0xFFDCFCE7),
      fallbackIcon: Icons.terminal_rounded,
    ),

    // --- Kategori Design ---
    Course(
      id: 'des-1',
      title: 'Belajar Desain UI / UX',
      instructor: 'Oleh Buk Ananda',
      rating: 4.5,
      reviewText: '(1100k)',
      reviewCount: 1100,
      price: 299000,
      priceFormatted: 'Rp. 299.000',
      category: 'Design',
      assetImage: 'assets/images/course_uiux.png',
      description:
          'Eksplorasi perancangan antarmuka aplikasi modern, user research, wireframing, interactive prototyping di Figma, dan design system.',
      studentCount: 1400,
      fallbackColor: Color(0xFFF3E8FF),
      fallbackIcon: Icons.palette_outlined,
    ),
    Course(
      id: 'des-2',
      title: 'Belajar Canva',
      instructor: 'Oleh Buk Ani',
      rating: 4.9,
      reviewText: '(2900k)',
      reviewCount: 2900,
      price: 179000,
      priceFormatted: 'Rp. 179.000',
      category: 'Design',
      assetImage: 'assets/images/course_canva.png',
      description:
          'Membuat konten visual profesional, banner promosi media sosial, presentasi kreatif, dan materi branding menggunakan Canva.',
      studentCount: 3100,
      fallbackColor: Color(0xFFE0F7FA),
      fallbackIcon: Icons.auto_awesome_rounded,
    ),
    Course(
      id: 'des-3',
      title: 'Belajar pinterest',
      instructor: 'Oleh Buk Aulia',
      rating: 4.5,
      reviewText: '(1000k)',
      reviewCount: 1000,
      price: 109000,
      priceFormatted: 'Rp. 109.000',
      category: 'Design',
      assetImage: 'assets/images/course_pinterest.png',
      description:
          'Strategi kurasi visual, optimasi pin, dan membangun audiens serta inspirasi desain kreatif melalui platform Pinterest.',
      studentCount: 820,
      fallbackColor: Color(0xFFFFEBEE),
      fallbackIcon: Icons.push_pin_outlined,
    ),

    // --- Kategori Basis Data ---
    Course(
      id: 'db-1',
      title: 'Belajar Basis Data SQL',
      instructor: 'Oleh Pak Faki',
      rating: 4.8,
      reviewText: '(1800k)',
      reviewCount: 1800,
      price: 119000,
      priceFormatted: 'Rp. 119.000',
      category: 'Basis Data',
      assetImage: 'assets/images/course_sql.png',
      description:
          'Kuasai DDL, DML, indexing, relasi tabel, subquery, join kompleks, dan manajemen basis data relasional MySQL/PostgreSQL.',
      studentCount: 2100,
      fallbackColor: Color(0xFFE8F5E9),
      fallbackIcon: Icons.storage_rounded,
    ),
    Course(
      id: 'db-2',
      title: 'Relational Database',
      instructor: 'Oleh Pak Ari',
      rating: 4.0,
      reviewText: '(900k)',
      reviewCount: 900,
      price: 129000,
      priceFormatted: 'Rp. 129.000',
      category: 'Basis Data',
      assetImage: 'assets/images/course_relational.png',
      description:
          'Prinsip normalisasi basis data (1NF-3NF), ERD design, ACID properties, dan integritas data enterprise.',
      studentCount: 760,
      fallbackColor: Color(0xFFFFF3E0),
      fallbackIcon: Icons.account_tree_outlined,
    ),
    Course(
      id: 'db-3',
      title: 'Document Database',
      instructor: 'Oleh Pak Riski',
      rating: 4.5,
      reviewText: '(1100k)',
      reviewCount: 1100,
      price: 109000,
      priceFormatted: 'Rp. 109.000',
      category: 'Basis Data',
      assetImage: 'assets/images/course_document_db.png',
      description:
          'Pengembangan NoSQL modern menggunakan MongoDB, model dokumen JSON/BSON, replikasi, dan agregasi data terdistribusi.',
      studentCount: 980,
      fallbackColor: Color(0xFFE1F5FE),
      fallbackIcon: Icons.folder_copy_outlined,
    ),

    // --- Kategori Language ---
    Course(
      id: 'lang-1',
      title: 'Bahasa Inggris 1',
      instructor: 'Oleh Buk Rania',
      rating: 4.8,
      reviewText: '(1800k)',
      reviewCount: 1800,
      price: 229000,
      priceFormatted: 'Rp. 229.000',
      category: 'Language',
      assetImage: 'assets/images/course_english1.png',
      description:
          'Fondasi tata bahasa Inggris, conversation sehari-hari, kosakata teknologi, dan latihan listening terpandu.',
      studentCount: 2400,
      fallbackColor: Color(0xFFFBE9E7),
      fallbackIcon: Icons.translate_rounded,
    ),
    Course(
      id: 'lang-2',
      title: 'Bahasa Inggris 2',
      instructor: 'Oleh Buk Rania',
      rating: 4.8,
      reviewText: '(1800k)',
      reviewCount: 1800,
      price: 329000,
      priceFormatted: 'Rp. 329.000',
      category: 'Language',
      assetImage: 'assets/images/course_english2.png',
      description:
          'Tingkat lanjutan untuk interview kerja internasional, penulisan technical email, dan presentasi profesional bahasa Inggris.',
      studentCount: 1900,
      fallbackColor: Color(0xFFEDE7F6),
      fallbackIcon: Icons.record_voice_over_outlined,
    ),
  ];

  /// Kursus untuk seksi "Kelas Populer" di Beranda
  static List<Course> get popularCourses => [
        allCourses[0], // Pemrograman Mobile
        allCourses[1], // Pemrograman Web
        allCourses[3], // Belajar Desain UI / UX
        allCourses[6], // Belajar Basis Data SQL
        allCourses[2], // Pemrograman Python
      ];

  /// Gabungan kursus utama untuk tab "Semua" di Katalog
  static List<Course> get catalogSemuaCourses => [
        allCourses[0], // Pemrograman Mobile
        allCourses[3], // Belajar Desain UI / UX
        allCourses[6], // Belajar Basis Data SQL
        allCourses[9], // Bahasa Inggris 1
        allCourses[1], // Pemrograman Web
        allCourses[4], // Belajar Canva
      ];

  /// Filter kursus berdasarkan kategori dan query pencarian
  static List<Course> filter({String? category, String? query}) {
    List<Course> list;
    if (category == null || category == 'Semua') {
      list = List.of(catalogSemuaCourses);
    } else {
      list = allCourses.where((c) => c.category.toLowerCase() == category.toLowerCase()).toList();
    }

    if (query != null && query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      list = list.where((c) {
        return c.title.toLowerCase().contains(q) ||
            c.instructor.toLowerCase().contains(q) ||
            c.category.toLowerCase().contains(q);
      }).toList();
    }

    return list;
  }

  /// Konversi ke CartCourseItem untuk kompatibilitas tampilan keranjang
  CartCourseItem toCartCourseItem() {
    return CartCourseItem(
      id: id,
      title: title,
      instructor: instructor,
      rating: '$rating (${reviewCount}k)',
      price: price,
      priceFormatted: priceFormatted,
      assetImage: assetImage,
      fallbackColor: fallbackColor,
      fallbackIcon: fallbackIcon,
    );
  }

  /// Konversi ke MyCourseItem untuk kompatibilitas tampilan video kursus
  MyCourseItem toMyCourseItem() {
    String label = title;
    final lower = title.toLowerCase();
    if (lower.contains('mobile') || lower.contains('flutter')) {
      label = 'Flutter Tutorial';
    } else if (lower.contains('web') || lower.contains('laravel')) {
      label = 'Laravel Tutorials';
    } else if (lower.contains('python')) {
      label = 'python';
    }
    return MyCourseItem(
      id: id,
      title: title,
      instructor: instructor,
      assetImage: assetImage,
      fallbackColor: fallbackColor,
      fallbackLabel: label,
      fallbackIcon: fallbackIcon,
    );
  }
}

/// Alias kompatibilitas ke model lama
typedef CourseModel = Course;

/// Model item kursus di dalam Keranjang EDUVIA
class CartCourseItem {
  final String id;
  final String title;
  final String instructor;
  final String rating;
  final int price;
  final String priceFormatted;
  final String assetImage;
  final Color fallbackColor;
  final IconData fallbackIcon;

  const CartCourseItem({
    required this.id,
    required this.title,
    required this.instructor,
    required this.rating,
    required this.price,
    required this.priceFormatted,
    required this.assetImage,
    required this.fallbackColor,
    this.fallbackIcon = Icons.school_rounded,
  });

  factory CartCourseItem.fromCourse(Course c) {
    return CartCourseItem(
      id: c.id,
      title: c.title,
      instructor: c.instructor,
      rating: '${c.rating} (${c.reviewCount}k)',
      price: c.price,
      priceFormatted: c.priceFormatted,
      assetImage: c.assetImage,
      fallbackColor: c.fallbackColor,
      fallbackIcon: c.fallbackIcon,
    );
  }

  Course toCourse() {
    for (final c in Course.allCourses) {
      if (c.id == id || c.title.toLowerCase() == title.toLowerCase()) {
        return c;
      }
    }
    return Course(
      id: id,
      title: title,
      instructor: instructor,
      rating: 4.5,
      reviewCount: 1100,
      price: price,
      priceFormatted: priceFormatted,
      category: 'Programming',
      assetImage: assetImage,
      fallbackColor: fallbackColor,
      fallbackIcon: fallbackIcon,
    );
  }

  /// Daftar 5 kursus default untuk kebutuhan demo/referensi
  static const List<CartCourseItem> defaultCartItems = [
    CartCourseItem(
      id: 'cart-1',
      title: 'Pemrograman Mobile',
      instructor: 'Oleh Buk Ananda',
      rating: '4.5 (1100k)',
      price: 199000,
      priceFormatted: 'Rp. 199.000',
      assetImage: 'assets/images/course_flutter.png',
      fallbackColor: Color(0xFF53C5F8),
      fallbackIcon: Icons.phone_android_rounded,
    ),
    CartCourseItem(
      id: 'cart-2',
      title: 'Pemrograman Web',
      instructor: 'Oleh Buk Ananda',
      rating: '4.5 (1100k)',
      price: 199000,
      priceFormatted: 'Rp. 199.000',
      assetImage: 'assets/images/course_web.png',
      fallbackColor: Color(0xFFF05340),
      fallbackIcon: Icons.laptop_mac_rounded,
    ),
    CartCourseItem(
      id: 'cart-3',
      title: 'Pemrograman Python',
      instructor: 'Oleh Buk Ananda',
      rating: '4.5 (1100k)',
      price: 199000,
      priceFormatted: 'Rp. 199.000',
      assetImage: 'assets/images/course_python.png',
      fallbackColor: Color(0xFF386EA0),
      fallbackIcon: Icons.terminal_rounded,
    ),
    CartCourseItem(
      id: 'cart-4',
      title: 'Bahasa Inggris 2',
      instructor: 'Oleh Buk Ananda',
      rating: '4.5 (1100k)',
      price: 199000,
      priceFormatted: 'Rp. 199.000',
      assetImage: 'assets/images/course_english2.png',
      fallbackColor: Color(0xFFEF4444),
      fallbackIcon: Icons.language_rounded,
    ),
    CartCourseItem(
      id: 'cart-5',
      title: 'Belajar Desain UI / UX',
      instructor: 'Oleh Buk Ananda',
      rating: '4.5 (1100k)',
      price: 199000,
      priceFormatted: 'Rp. 199.000',
      assetImage: 'assets/images/course_uiux.png',
      fallbackColor: Color(0xFF8B5CF6),
      fallbackIcon: Icons.design_services_rounded,
    ),
  ];
}

/// Model data khusus halaman "Kursus Saya" sesuai spesifikasi 7 Frame Figma
class MyCourseItem {
  final String id;
  final String title;
  final String instructor;
  final String assetImage;
  final Color fallbackColor;
  final String fallbackLabel;
  final IconData fallbackIcon;

  const MyCourseItem({
    required this.id,
    required this.title,
    required this.instructor,
    required this.assetImage,
    required this.fallbackColor,
    required this.fallbackLabel,
    this.fallbackIcon = Icons.school_rounded,
  });

  factory MyCourseItem.fromCourse(Course c) {
    String label = c.title;
    final lower = c.title.toLowerCase();
    if (lower.contains('mobile') || lower.contains('flutter')) {
      label = 'Flutter Tutorial';
    } else if (lower.contains('web') || lower.contains('laravel')) {
      label = 'Laravel Tutorials';
    } else if (lower.contains('python')) {
      label = 'python';
    }
    return MyCourseItem(
      id: c.id,
      title: c.title,
      instructor: c.instructor,
      assetImage: c.assetImage,
      fallbackColor: c.fallbackColor,
      fallbackLabel: label,
      fallbackIcon: c.fallbackIcon,
    );
  }

  Course toCourse() {
    for (final c in Course.allCourses) {
      if (c.id == id || c.title.toLowerCase() == title.toLowerCase()) {
        return c;
      }
    }
    return Course(
      id: id,
      title: title,
      instructor: instructor,
      rating: 4.5,
      reviewCount: 1100,
      price: 199000,
      category: 'Programming',
      assetImage: assetImage,
      fallbackColor: fallbackColor,
      fallbackIcon: fallbackIcon,
    );
  }

  /// Daftar 3 kursus terdaftar pada Frame 1 Kursus Saya
  static const List<MyCourseItem> defaultCourses = [
    MyCourseItem(
      id: 'my-course-mobile',
      title: 'Pemograman Mobile',
      instructor: 'Oleh Buk Ananda',
      assetImage: 'assets/images/course_flutter.png',
      fallbackColor: Color(0xFF53C5F8),
      fallbackLabel: 'Flutter Tutorial',
      fallbackIcon: Icons.phone_android_rounded,
    ),
    MyCourseItem(
      id: 'my-course-web',
      title: 'Pemograman Web',
      instructor: 'Oleh Pak Ikhwan',
      assetImage: 'assets/images/course_web.png',
      fallbackColor: Color(0xFFF05340),
      fallbackLabel: 'Laravel Tutorials',
      fallbackIcon: Icons.laptop_mac_rounded,
    ),
    MyCourseItem(
      id: 'my-course-python',
      title: 'Pemrograman Python',
      instructor: 'Oleh Buk Annisa Karima',
      assetImage: 'assets/images/course_python.png',
      fallbackColor: Color(0xFF386EA0),
      fallbackLabel: 'python',
      fallbackIcon: Icons.terminal_rounded,
    ),
  ];
}
