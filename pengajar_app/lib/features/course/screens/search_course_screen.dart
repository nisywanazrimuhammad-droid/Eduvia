import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/course_api_service.dart';
import '../models/course_model.dart';

class SearchCourseScreen extends StatefulWidget {
  final String initialQuery;

  const SearchCourseScreen({super.key, this.initialQuery = 'Python'});

  @override
  State<SearchCourseScreen> createState() => _SearchCourseScreenState();
}

class _SearchCourseScreenState extends State<SearchCourseScreen> {
  late final TextEditingController _searchController;
  late List<Course> _allCourses;
  String _query = '';
  bool _isSearching = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _searchController = TextEditingController(text: widget.initialQuery);
    _allCourses = AppState.instance.isAuthenticated
        ? List<Course>.from(AppState.instance.courses)
        : Course.initialDummyCourses;

    if (AppState.instance.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _searchRemote(_query));
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchRemote(String query) async {
    if (!AppState.instance.isAuthenticated) return;
    if (mounted) setState(() => _isSearching = true);
    try {
      final raw = await CourseApiService.instance.fetchCourses(
        search: query.trim().isEmpty ? null : query.trim(),
      );
      if (mounted) {
        setState(() {
          _allCourses = raw.map(Course.fromApiJson).toList();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mencari kelas: $e'),
            backgroundColor: AppColors.redAlert,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  void _onQueryChanged(String val) {
    setState(() {
      _query = val;
    });
    if (AppState.instance.isAuthenticated) {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 350), () {
        _searchRemote(val);
      });
    }
  }

  List<Course> get _searchResults {
    if (_query.trim().isEmpty) return _allCourses;
    return _allCourses.where((c) {
      return c.title.toLowerCase().contains(_query.toLowerCase()) ||
          c.category.toLowerCase().contains(_query.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = _searchResults;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(left: 8, right: 16),
          child: Row(
            children: [
              // Tombol Back Panah Kiri
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textHeading),
                onPressed: () => Navigator.pop(context),
              ),

              // Search TextField Rounded Kapsul/Pill
              Expanded(
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE2DDFE), width: 1.2),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onQueryChanged,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textHeading,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cari kursus...',
                      hintStyle: const TextStyle(fontSize: 13, color: AppColors.authHint),
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.authHint, size: 20),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.authHint),
                              onPressed: () {
                                _searchController.clear();
                                _onQueryChanged('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Tombol "Batal"
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Text(
                  'Batal',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.buttonPurple,
                  ),
                ),
              ),
            ],
          ),
        ),
        bottom: _isSearching
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(
                  minHeight: 2,
                  color: AppColors.buttonPurple,
                ),
              )
            : null,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),

          // Indikator Hasil Pencarian
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Text(
              'Ditemukan ${results.length} hasil untuk "$_query":',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSubtitle,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 6),

          // List Hasil Pencarian
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off_rounded, size: 48, color: Colors.grey[300]),
                        const SizedBox(height: 8),
                        Text(
                          'Tidak ada kursus ditemukan untuk "$_query"',
                          style: const TextStyle(color: AppColors.textSubtitle, fontSize: 13),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final course = results[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFF0EDFD), width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Thumbnail Kotak Rounded 70x70
                            Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    course.thumbnailColor,
                                    course.thumbnailColorEnd ?? course.thumbnailColor.withValues(alpha: 0.8),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Center(
                                child: Icon(course.icon, color: Colors.white, size: 30),
                              ),
                            ),
                            const SizedBox(width: 14),

                            // Detail Kursus
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    course.title,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textHeading,
                                    ),
                                  ),
                                  const SizedBox(height: 4),

                                  // Rating & Pelajar
                                  Text(
                                    '⭐ ${course.rating} | 👥 ${course.studentCount} Pelajar',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSubtitle,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  // Badge Status "Aktif"
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE6F8EE),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      course.status,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF22C55E),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
