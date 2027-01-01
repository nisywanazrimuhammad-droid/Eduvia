import 'package:flutter/material.dart';

/// Model jadwal kelas live (termasuk Jitsi Meet `meeting_url`) pada kursus pelajar.
class StudentScheduleItem {
  final int id;
  final int courseId;
  final String title;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final String? room;
  final String? locationName;
  final String? address;
  final bool isOffline;
  final String? meetingUrl;

  const StudentScheduleItem({
    required this.id,
    required this.courseId,
    required this.title,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.room,
    this.locationName,
    this.address,
    this.isOffline = false,
    this.meetingUrl,
  });

  bool get hasMeetingUrl =>
      meetingUrl != null && meetingUrl!.trim().isNotEmpty;

  String get timeRangeLabel => '$dayOfWeek, $startTime - $endTime';

  factory StudentScheduleItem.fromJson(Map<String, dynamic> json) {
    return StudentScheduleItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      courseId: (json['course_id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? 'Sesi Kelas Live',
      dayOfWeek: (json['day_of_week'] as String?) ?? '-',
      startTime: (json['start_time'] as String?) ?? '08:00',
      endTime: (json['end_time'] as String?) ?? '10:00',
      room: json['room'] as String?,
      locationName: json['location_name'] as String?,
      address: json['address'] as String?,
      isOffline: (json['is_offline'] as bool?) ?? false,
      meetingUrl: (json['meeting_url'] as String?)?.trim(),
    );
  }
}

/// Model materi pembelajaran (video/pdf/article/quiz) dari `/api/v1/courses/{id}/lessons`.
class StudentLessonItem {
  final int id;
  final int courseId;
  final String title;
  final String? description;
  final String type;
  final String? fileUrl;
  final String? thumbnail;
  final String? durationLabel;
  final int durationSeconds;
  final int orderIndex;
  final bool isPreview;
  final bool isPublished;
  final bool isCompleted;
  final int lastWatchedSecond;

  const StudentLessonItem({
    required this.id,
    required this.courseId,
    required this.title,
    this.description,
    this.type = 'video',
    this.fileUrl,
    this.thumbnail,
    this.durationLabel,
    this.durationSeconds = 0,
    this.orderIndex = 1,
    this.isPreview = false,
    this.isPublished = true,
    this.isCompleted = false,
    this.lastWatchedSecond = 0,
  });

  bool get isVideo => type.toLowerCase() == 'video';
  bool get isPdf => type.toLowerCase() == 'pdf';
  bool get hasPlayableUrl => fileUrl != null && fileUrl!.trim().isNotEmpty;

  String get displayDuration {
    if (durationLabel != null && durationLabel!.trim().isNotEmpty) {
      return durationLabel!;
    }
    if (durationSeconds > 0) {
      final mins = (durationSeconds / 60).ceil();
      return '$mins menit';
    }
    return isPdf ? 'Dokumen PDF' : 'Materi Kursus';
  }

  StudentLessonItem copyWith({
    bool? isCompleted,
    int? lastWatchedSecond,
  }) {
    return StudentLessonItem(
      id: id,
      courseId: courseId,
      title: title,
      description: description,
      type: type,
      fileUrl: fileUrl,
      thumbnail: thumbnail,
      durationLabel: durationLabel,
      durationSeconds: durationSeconds,
      orderIndex: orderIndex,
      isPreview: isPreview,
      isPublished: isPublished,
      isCompleted: isCompleted ?? this.isCompleted,
      lastWatchedSecond: lastWatchedSecond ?? this.lastWatchedSecond,
    );
  }

  factory StudentLessonItem.fromJson(Map<String, dynamic> json) {
    final resolvedUrl =
        ((json['file_url'] ?? json['video_url']) as String?)?.trim();
    return StudentLessonItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      courseId: (json['course_id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? 'Materi Pembelajaran',
      description: json['description'] as String?,
      type: ((json['type'] as String?) ?? 'video').toLowerCase(),
      fileUrl: (resolvedUrl != null && resolvedUrl.isNotEmpty)
          ? resolvedUrl
          : null,
      thumbnail: json['thumbnail'] as String?,
      durationLabel: json['duration_label'] as String?,
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 0,
      orderIndex: (json['order_index'] as num?)?.toInt() ?? 1,
      isPreview: (json['is_preview'] as bool?) ?? false,
      isPublished: (json['is_published'] as bool?) ?? true,
      isCompleted: (json['is_completed'] as bool?) ?? false,
      lastWatchedSecond: (json['last_watched_second'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Model kategori kursus dari `/api/v1/categories`.
class StudentCategoryItem {
  final int id;
  final String name;
  final String slug;
  final String? icon;

  const StudentCategoryItem({
    required this.id,
    required this.name,
    required this.slug,
    this.icon,
  });

  factory StudentCategoryItem.fromJson(Map<String, dynamic> json) {
    return StudentCategoryItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? 'Lainnya',
      slug: (json['slug'] as String?) ?? '',
      icon: json['icon'] as String?,
    );
  }
}

/// Model layanan ongkir dari `/api/v1/shipping/check-ongkir`.
class ShippingServiceOption {
  final String service;
  final String description;
  final int cost;
  final String etd;

  const ShippingServiceOption({
    required this.service,
    required this.description,
    required this.cost,
    required this.etd,
  });

  String get costFormatted => Course.formatRupiah(cost);

  factory ShippingServiceOption.fromJson(Map<String, dynamic> json) {
    return ShippingServiceOption(
      service: (json['service'] as String?) ?? 'REG',
      description: (json['description'] as String?) ?? 'Layanan Reguler',
      cost: (json['cost'] as num?)?.round() ?? 0,
      etd: (json['etd'] as String?) ?? '2-3 hari',
    );
  }
}

/// Model notifikasi pelajar dari `/api/v1/notifications`.
class StudentNotificationItem {
  final int id;
  final String title;
  final String body;
  final String category;
  final bool isRead;
  final String? sentAt;

  const StudentNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.isRead,
    this.sentAt,
  });

  StudentNotificationItem copyWith({bool? isRead}) {
    return StudentNotificationItem(
      id: id,
      title: title,
      body: body,
      category: category,
      isRead: isRead ?? this.isRead,
      sentAt: sentAt,
    );
  }

  factory StudentNotificationItem.fromJson(Map<String, dynamic> json) {
    return StudentNotificationItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? 'Notifikasi EduVia',
      body: (json['body'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'general',
      isRead: (json['is_read'] as bool?) ?? false,
      sentAt: json['sent_at'] as String?,
    );
  }
}

/// Model data Kursus terpusat aplikasi EDUVIA.
class Course {
  final String id;
  final int? apiId;
  final int? instructorId;
  final int? cartItemId;
  final int? enrollmentId;
  final String? certificateCode;
  final String? slug;
  final String title;
  final String instructor;
  final double rating;
  final String reviewText;
  final int reviewCount;
  final int price;
  final String priceFormatted;
  final String category;
  final String assetImage;
  final String? thumbnailUrl;
  final String? summary;
  final String description;
  final int studentCount;
  final int originalPrice;
  final String? originalPriceFormatted;
  final String updateDate;
  final String tag;
  final bool? isAvailable;
  final bool isPopular;
  final int lessonsCount;
  final double progressPercent;
  final List<StudentScheduleItem> schedules;
  final List<StudentLessonItem> previewLessons;
  final Color fallbackColor;
  final IconData fallbackIcon;

  const Course({
    required this.id,
    this.apiId,
    this.instructorId,
    this.cartItemId,
    this.enrollmentId,
    this.certificateCode,
    this.slug,
    required this.title,
    required this.instructor,
    required this.rating,
    required this.reviewCount,
    required this.price,
    String? reviewText,
    String? priceFormatted,
    required this.category,
    String? assetImage,
    this.thumbnailUrl,
    this.summary,
    this.description =
        'Tingkatkan keahlian praktis dan portofolio kamu lewat materi terstruktur, studi kasus industri, dan proyek nyata.',
    this.studentCount = 800,
    this.originalPrice = 299000,
    this.originalPriceFormatted,
    this.updateDate = 'Update 20 Oktober',
    this.tag = 'Populer',
    this.isAvailable,
    this.isPopular = false,
    this.lessonsCount = 0,
    this.progressPercent = 0,
    this.schedules = const [],
    this.previewLessons = const [],
    this.fallbackColor = const Color(0xFFE2F8FB),
    this.fallbackIcon = Icons.code_rounded,
  })  : reviewText = reviewText ?? '(${reviewCount}k)',
        priceFormatted = priceFormatted ?? 'Rp. $price',
        assetImage = assetImage ?? 'assets/images/course_flutter.png';

  int? get numericCourseId => apiId ?? int.tryParse(id);

  bool get isProgramming => category.toLowerCase() == 'programming';

  bool get canPurchaseOrOpen => isAvailable ?? isProgramming;

  static String formatRupiah(num amount) {
    final rounded = amount.round().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < rounded.length; i++) {
      final remaining = rounded.length - i;
      buffer.write(rounded[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp. $buffer';
  }

  Course copyWith({
    String? id,
    int? apiId,
    int? instructorId,
    int? cartItemId,
    int? enrollmentId,
    String? certificateCode,
    String? slug,
    String? title,
    String? instructor,
    double? rating,
    String? reviewText,
    int? reviewCount,
    int? price,
    String? priceFormatted,
    String? category,
    String? assetImage,
    String? thumbnailUrl,
    String? summary,
    String? description,
    int? studentCount,
    int? originalPrice,
    String? originalPriceFormatted,
    String? updateDate,
    String? tag,
    bool? isAvailable,
    bool? isPopular,
    int? lessonsCount,
    double? progressPercent,
    List<StudentScheduleItem>? schedules,
    List<StudentLessonItem>? previewLessons,
    Color? fallbackColor,
    IconData? fallbackIcon,
  }) {
    return Course(
      id: id ?? this.id,
      apiId: apiId ?? this.apiId,
      instructorId: instructorId ?? this.instructorId,
      cartItemId: cartItemId ?? this.cartItemId,
      enrollmentId: enrollmentId ?? this.enrollmentId,
      certificateCode: certificateCode ?? this.certificateCode,
      slug: slug ?? this.slug,
      title: title ?? this.title,
      instructor: instructor ?? this.instructor,
      rating: rating ?? this.rating,
      reviewText: reviewText ?? this.reviewText,
      reviewCount: reviewCount ?? this.reviewCount,
      price: price ?? this.price,
      priceFormatted: priceFormatted ?? this.priceFormatted,
      category: category ?? this.category,
      assetImage: assetImage ?? this.assetImage,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      summary: summary ?? this.summary,
      description: description ?? this.description,
      studentCount: studentCount ?? this.studentCount,
      originalPrice: originalPrice ?? this.originalPrice,
      originalPriceFormatted:
          originalPriceFormatted ?? this.originalPriceFormatted,
      updateDate: updateDate ?? this.updateDate,
      tag: tag ?? this.tag,
      isAvailable: isAvailable ?? this.isAvailable,
      isPopular: isPopular ?? this.isPopular,
      lessonsCount: lessonsCount ?? this.lessonsCount,
      progressPercent: progressPercent ?? this.progressPercent,
      schedules: schedules ?? this.schedules,
      previewLessons: previewLessons ?? this.previewLessons,
      fallbackColor: fallbackColor ?? this.fallbackColor,
      fallbackIcon: fallbackIcon ?? this.fallbackIcon,
    );
  }

  factory Course.fromApiJson(
    Map<String, dynamic> json, {
    int? cartItemId,
    int? enrollmentId,
    double? progressPercent,
    String? certificateCode,
  }) {
    final numericId = (json['id'] as num?)?.toInt();
    final instructorIdVal = (json['instructor_id'] as num?)?.toInt();
    final title = (json['title'] as String?) ?? 'Kursus EduVia';
    final categoryObj = json['category'] as Map<String, dynamic>?;
    final categoryName =
        (categoryObj?['name'] as String?) ?? _inferCategoryFromTitle(title);

    final rawInstructor = (json['instructor'] as String?) ?? 'Tim Pengajar EduVia';
    final displayInstructor = rawInstructor.toLowerCase().startsWith('oleh ')
        ? rawInstructor
        : 'Oleh $rawInstructor';

    final priceNum = (json['price'] as num?)?.round() ?? 0;
    final origNum =
        (json['original_price'] as num?)?.round() ?? (priceNum + 100000);
    final rawThumbnail = (json['thumbnail'] as String?)?.trim();
    final assetPath = (rawThumbnail != null && rawThumbnail.startsWith('assets/'))
        ? rawThumbnail
        : _inferAssetForTitle(title, categoryName);

    final schedulesJson = json['schedules'] as List<dynamic>? ?? const [];
    final schedules = schedulesJson
        .whereType<Map<String, dynamic>>()
        .map(StudentScheduleItem.fromJson)
        .toList();

    final previewsJson = json['preview_lessons'] as List<dynamic>? ?? const [];
    final previews = previewsJson
        .whereType<Map<String, dynamic>>()
        .map(StudentLessonItem.fromJson)
        .toList();

    final reviewCountVal = (json['review_count'] as num?)?.toInt() ?? 0;
    final ratingVal = (json['rating'] as num?)?.toDouble() ?? 4.5;

    return Course(
      id: numericId != null ? numericId.toString() : title,
      apiId: numericId,
      instructorId: instructorIdVal,
      cartItemId: cartItemId,
      enrollmentId: enrollmentId,
      certificateCode: certificateCode,
      slug: json['slug'] as String?,
      title: title,
      instructor: displayInstructor,
      rating: ratingVal,
      reviewText: '(${reviewCountVal}k)',
      reviewCount: reviewCountVal,
      price: priceNum,
      priceFormatted:
          (json['price_formatted'] as String?) ?? formatRupiah(priceNum),
      category: categoryName,
      assetImage: assetPath,
      thumbnailUrl: rawThumbnail,
      summary: json['summary'] as String?,
      description: (json['description'] as String?) ??
          (json['summary'] as String?) ??
          'Tingkatkan keahlian praktis bersama mentor EduVia.',
      studentCount: (json['student_count'] as num?)?.toInt() ?? 200,
      originalPrice: origNum,
      originalPriceFormatted: (json['original_price_formatted'] as String?) ??
          formatRupiah(origNum),
      updateDate: (json['updated_label'] as String?) ?? 'Update Terbaru',
      tag: (json['tag'] as String?) ?? 'Populer',
      isAvailable: json['is_available'] as bool?,
      isPopular: (json['is_popular'] as bool?) ?? false,
      lessonsCount: (json['lessons_count'] as num?)?.toInt() ?? previews.length,
      progressPercent: progressPercent ?? 0,
      schedules: schedules,
      previewLessons: previews,
      fallbackColor: _inferColor(title, categoryName),
      fallbackIcon: _inferIcon(title, categoryName),
    );
  }

  static String _inferCategoryFromTitle(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('canva') ||
        lower.contains('ui') ||
        lower.contains('pinterest') ||
        lower.contains('desain')) {
      return 'Design';
    }
    if (lower.contains('sql') ||
        lower.contains('database') ||
        lower.contains('basis data')) {
      return 'Basis Data';
    }
    if (lower.contains('inggris') || lower.contains('language')) {
      return 'Language';
    }
    return 'Programming';
  }

  static String _inferAssetForTitle(String title, String category) {
    final lower = title.toLowerCase();
    if (lower.contains('web') || lower.contains('laravel')) {
      return 'assets/images/course_web.png';
    }
    if (lower.contains('python')) {
      return 'assets/images/course_python.png';
    }
    if (lower.contains('ui') || lower.contains('desain')) {
      return 'assets/images/course_uiux.png';
    }
    if (lower.contains('canva')) {
      return 'assets/images/course_canva.png';
    }
    if (lower.contains('pinterest')) {
      return 'assets/images/course_pinterest.png';
    }
    if (lower.contains('sql')) {
      return 'assets/images/course_sql.png';
    }
    if (lower.contains('relational')) {
      return 'assets/images/course_relational.png';
    }
    if (lower.contains('document')) {
      return 'assets/images/course_document_db.png';
    }
    if (lower.contains('inggris 2')) {
      return 'assets/images/course_english2.png';
    }
    if (lower.contains('inggris')) {
      return 'assets/images/course_english1.png';
    }
    if (category.toLowerCase() == 'design') {
      return 'assets/images/course_uiux.png';
    }
    return 'assets/images/course_flutter.png';
  }

  static Color _inferColor(String title, String category) {
    final lower = title.toLowerCase();
    if (lower.contains('web') || lower.contains('laravel')) {
      return const Color(0xFFF05340);
    }
    if (lower.contains('python')) {
      return const Color(0xFF386EA0);
    }
    if (category.toLowerCase() == 'design') {
      return const Color(0xFFF3E8FF);
    }
    if (category.toLowerCase() == 'basis data') {
      return const Color(0xFFE8F5E9);
    }
    if (category.toLowerCase() == 'language') {
      return const Color(0xFFEDE7F6);
    }
    return const Color(0xFF53C5F8);
  }

  static IconData _inferIcon(String title, String category) {
    final lower = title.toLowerCase();
    if (lower.contains('web') || lower.contains('laravel')) {
      return Icons.laptop_mac_rounded;
    }
    if (lower.contains('python')) {
      return Icons.terminal_rounded;
    }
    if (category.toLowerCase() == 'design') {
      return Icons.palette_outlined;
    }
    if (category.toLowerCase() == 'basis data') {
      return Icons.storage_rounded;
    }
    if (category.toLowerCase() == 'language') {
      return Icons.translate_rounded;
    }
    return Icons.phone_android_rounded;
  }

  /// Daftar seluruh 11 kursus sesuai spesifikasi Figma.
  static const List<Course> allCourses = [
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

  static List<Course> get popularCourses => [
        allCourses[0],
        allCourses[1],
        allCourses[3],
        allCourses[6],
        allCourses[2],
      ];

  static List<Course> get catalogSemuaCourses => [
        allCourses[0],
        allCourses[3],
        allCourses[6],
        allCourses[9],
        allCourses[1],
        allCourses[4],
      ];

  static List<Course> filter({
    String? category,
    String? query,
    List<Course>? source,
  }) {
    List<Course> list;
    if (source != null && source.isNotEmpty) {
      if (category == null || category == 'Semua') {
        list = List.of(source);
      } else {
        final target = category.toLowerCase();
        list = source.where((c) {
          final cat = c.category.toLowerCase();
          if (cat == target) return true;
          if (target == 'programming' &&
              const {'web', 'mobile', 'python'}.contains(cat)) {
            return true;
          }
          if (target == 'design' && cat.contains('ui/ux')) {
            return true;
          }
          return false;
        }).toList();
      }
    } else {
      if (category == null || category == 'Semua') {
        list = List.of(catalogSemuaCourses);
      } else {
        list = allCourses
            .where((c) => c.category.toLowerCase() == category.toLowerCase())
            .toList();
      }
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

  CartCourseItem toCartCourseItem() {
    return CartCourseItem(
      id: id,
      apiId: numericCourseId,
      title: title,
      instructor: instructor,
      rating: '$rating (${reviewCount}k)',
      price: price,
      priceFormatted: priceFormatted,
      assetImage: assetImage,
      thumbnailUrl: thumbnailUrl,
      fallbackColor: fallbackColor,
      fallbackIcon: fallbackIcon,
    );
  }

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
      courseId: numericCourseId,
      instructorId: instructorId,
      enrollmentId: enrollmentId,
      certificateCode: certificateCode,
      title: title,
      instructor: instructor,
      assetImage: assetImage,
      thumbnailUrl: thumbnailUrl,
      fallbackColor: fallbackColor,
      fallbackLabel: label,
      fallbackIcon: fallbackIcon,
      progressPercent: progressPercent,
      schedules: schedules,
    );
  }
}

typedef CourseModel = Course;

/// Model item kursus di dalam Keranjang EDUVIA.
class CartCourseItem {
  final String id;
  final int? apiId;
  final String title;
  final String instructor;
  final String rating;
  final int price;
  final String priceFormatted;
  final String assetImage;
  final String? thumbnailUrl;
  final Color fallbackColor;
  final IconData fallbackIcon;

  const CartCourseItem({
    required this.id,
    this.apiId,
    required this.title,
    required this.instructor,
    required this.rating,
    required this.price,
    required this.priceFormatted,
    required this.assetImage,
    this.thumbnailUrl,
    required this.fallbackColor,
    this.fallbackIcon = Icons.school_rounded,
  });

  factory CartCourseItem.fromCourse(Course c) {
    return CartCourseItem(
      id: c.id,
      apiId: c.numericCourseId,
      title: c.title,
      instructor: c.instructor,
      rating: '${c.rating} (${c.reviewCount}k)',
      price: c.price,
      priceFormatted: c.priceFormatted,
      assetImage: c.assetImage,
      thumbnailUrl: c.thumbnailUrl,
      fallbackColor: c.fallbackColor,
      fallbackIcon: c.fallbackIcon,
    );
  }

  Course toCourse() {
    for (final c in Course.allCourses) {
      if (c.id == id || c.title.toLowerCase() == title.toLowerCase()) {
        return c.copyWith(apiId: apiId ?? c.apiId);
      }
    }
    return Course(
      id: id,
      apiId: apiId ?? int.tryParse(id),
      title: title,
      instructor: instructor,
      rating: 4.5,
      reviewCount: 1100,
      price: price,
      priceFormatted: priceFormatted,
      category: 'Programming',
      assetImage: assetImage,
      thumbnailUrl: thumbnailUrl,
      fallbackColor: fallbackColor,
      fallbackIcon: fallbackIcon,
    );
  }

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

/// Model data khusus halaman "Kursus Saya".
class MyCourseItem {
  final String id;
  final int? courseId;
  final int? instructorId;
  final int? enrollmentId;
  final String? certificateCode;
  final String title;
  final String instructor;
  final String assetImage;
  final String? thumbnailUrl;
  final Color fallbackColor;
  final String fallbackLabel;
  final IconData fallbackIcon;
  final double progressPercent;
  final List<StudentScheduleItem> schedules;

  const MyCourseItem({
    required this.id,
    this.courseId,
    this.instructorId,
    this.enrollmentId,
    this.certificateCode,
    required this.title,
    required this.instructor,
    required this.assetImage,
    this.thumbnailUrl,
    required this.fallbackColor,
    required this.fallbackLabel,
    this.fallbackIcon = Icons.school_rounded,
    this.progressPercent = 0,
    this.schedules = const [],
  });

  int? get numericCourseId => courseId ?? int.tryParse(id);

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
      courseId: c.numericCourseId,
      instructorId: c.instructorId,
      enrollmentId: c.enrollmentId,
      certificateCode: c.certificateCode,
      title: c.title,
      instructor: c.instructor,
      assetImage: c.assetImage,
      thumbnailUrl: c.thumbnailUrl,
      fallbackColor: c.fallbackColor,
      fallbackLabel: label,
      fallbackIcon: c.fallbackIcon,
      progressPercent: c.progressPercent,
      schedules: c.schedules,
    );
  }

  Course toCourse() {
    for (final c in Course.allCourses) {
      if (c.id == id || c.title.toLowerCase() == title.toLowerCase()) {
        return c.copyWith(
          apiId: courseId ?? c.apiId,
          enrollmentId: enrollmentId,
          progressPercent: progressPercent,
          schedules: schedules,
        );
      }
    }
    return Course(
      id: id,
      apiId: courseId ?? int.tryParse(id),
      enrollmentId: enrollmentId,
      title: title,
      instructor: instructor,
      rating: 4.5,
      reviewCount: 1100,
      price: 199000,
      category: 'Programming',
      assetImage: assetImage,
      thumbnailUrl: thumbnailUrl,
      progressPercent: progressPercent,
      schedules: schedules,
      fallbackColor: fallbackColor,
      fallbackIcon: fallbackIcon,
    );
  }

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
