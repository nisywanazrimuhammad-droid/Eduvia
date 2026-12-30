import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../services/app_service.dart';
import '../widgets/course_thumbnail.dart';
import 'course_detail_screen.dart';

/// Halaman Eksplorasi Katalog EDUVIA (Mengimplementasikan 7 Frame Lengkap)
class ExploreCatalogScreen extends StatefulWidget {
  final String initialCategory;

  const ExploreCatalogScreen({
    super.key,
    this.initialCategory = 'Semua',
  });

  /// Menampilkan Pop-up Dialog Frame 7 jika memilih kategori/kursus di luar Programming
  static void showUnavailableDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black38,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 46),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          decoration: BoxDecoration(
            color: const Color(0xFF5E5C5C),
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Halaman Ini Belum\nTersedia Silakan Pilih\nYang Lainnya Selain\nKategori programming',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: 64,
                height: 26,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA3DDB0),
                    foregroundColor: Colors.black,
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Oke',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  State<ExploreCatalogScreen> createState() => _ExploreCatalogScreenState();
}

class _ExploreCatalogScreenState extends State<ExploreCatalogScreen> {
  late String _selectedCategory;
  final TextEditingController _searchController = TextEditingController();

  static const Color cyanTopGradient = Color(0xFF88E2E5);
  static const Color cyanActiveChip = Color(0xFF79CAD0);
  static const Color pricePurple = Color(0xFF520BE1);
  static const Color starYellow = Color(0xFFFFC107);

  final List<String> _defaultCategories = [
    'Semua',
    'Programming',
    'Design',
    'Basis Data',
    'Language',
    'Lainnya',
  ];

  bool get _isWidgetTestBinding => WidgetsBinding.instance.runtimeType
      .toString()
      .contains('TestWidgetsFlutterBinding');

  List<String> get _categories {
    if (AppService.instance.apiCategories.isEmpty) {
      return _defaultCategories;
    }
    final merged = <String>['Semua'];
    for (final cat in AppService.instance.apiCategories) {
      if (!merged.any((m) => m.toLowerCase() == cat.name.toLowerCase())) {
        merged.add(cat.name);
      }
    }
    if (!merged.contains('Lainnya')) {
      merged.add('Lainnya');
    }
    return merged;
  }

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    if (!_isWidgetTestBinding) {
      AppService.instance.loadPublicCatalog();
    }
  }

  @override
  void didUpdateWidget(covariant ExploreCatalogScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCategory != widget.initialCategory) {
      _selectedCategory = widget.initialCategory;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onCourseTapped(Course course) {
    if (course.canPurchaseOrOpen) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CourseDetailScreen(course: course),
        ),
      );
    } else {
      // Prototype Frame 7: Munculkan popup ketersediaan
      ExploreCatalogScreen.showUnavailableDialog(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppService.instance,
      builder: (context, _) {
        final query = _searchController.text.trim();
        final apiSource = AppService.instance.apiCatalogCourses;
        final displayedCourses = Course.filter(
          category: _selectedCategory,
          query: query,
          source: apiSource.isNotEmpty ? apiSource : null,
        );

        return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==========================================
            // HEADER DENGAN GRADASI CYAN & SEARCH BAR
            // ==========================================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    cyanTopGradient,
                    Colors.white,
                  ],
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'Eksplorasi Katalog',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Search Bar Kapsul
                  Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(0, 0, 0, 0.05),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(fontSize: 12, color: Colors.black),
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                        prefixIcon: Icon(Icons.search, color: Colors.grey, size: 20),
                        hintText: 'Cari kursus atau materi...',
                        hintStyle: TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ==========================================
            // BARIS CHIP FILTER KATEGORI (HORIZONTAL)
            // ==========================================
            SizedBox(
              height: 34,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = cat;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? cyanActiveChip : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected ? cyanActiveChip : const Color(0xFFDDDDDD),
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        cat,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),

            // ==========================================
            // DAFTAR KURSUS / TAMPILAN KATEGORI "LAINNYA"
            // ==========================================
            Expanded(
              child: _selectedCategory == 'Lainnya'
                  ? _buildEmptyStateLainnya()
                  : displayedCourses.isEmpty
                      ? const Center(
                          child: Text(
                            'Tidak ada kursus ditemukan',
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          itemCount: displayedCourses.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final course = displayedCourses[index];
                            return _buildCourseCard(course);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
      },
    );
  }

  /// Tampilan Khusus Kategori "Lainnya" (Frame 6)
  Widget _buildEmptyStateLainnya() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(
            Icons.menu_book_outlined,
            size: 80,
            color: Color(0xFFD0D0D0),
          ),
          SizedBox(height: 14),
          Text(
            'Produk Kategori Ini\nBelum Tersedia',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFFB0B0B0),
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  /// Kartu Kursus Vertikal di Katalog
  Widget _buildCourseCard(Course course) {
    return InkWell(
      onTap: () => _onCourseTapped(course),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.05),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail Kursus (68x68, rounded 12)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 68,
                height: 68,
                child: CourseThumbnail(
                  thumbnailUrl: course.thumbnailUrl,
                  assetImage: course.assetImage,
                  fallbackColor: course.fallbackColor,
                  fallbackIcon: course.fallbackIcon,
                  width: 68,
                  height: 68,
                  iconSize: 32,
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Informasi Kursus
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul
                  Text(
                    course.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 2),

                  // Pemateri
                  Text(
                    course.instructor,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF777777),
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Rating & Ulasan
                  Row(
                    children: [
                      const Icon(Icons.star, color: starYellow, size: 15),
                      const SizedBox(width: 4),
                      Text(
                        '${course.rating}  ${course.reviewText}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF555555),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Harga
                  Text(
                    course.priceFormatted,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: pricePurple,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
