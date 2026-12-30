import 'dart:async';

import 'package:flutter/material.dart';
import '../services/app_service.dart';
import 'home_screen.dart';
import 'explore_catalog_screen.dart';
import 'my_courses_screen.dart';
import 'profile_screen.dart';

/// Navigasi Bawah Utama EDUVIA (MainNavigationScreen)
class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;
  final String initialExploreCategory;

  const MainNavigationScreen({
    super.key,
    this.initialIndex = 0,
    this.initialExploreCategory = 'Semua',
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;
  late String _exploreCategory;

  static const Color navBgColor = Color(0xFF88E2E5);

  bool get _isWidgetTestBinding => WidgetsBinding.instance.runtimeType
      .toString()
      .contains('TestWidgetsFlutterBinding');

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _exploreCategory = widget.initialExploreCategory;
    if (!_isWidgetTestBinding) {
      unawaited(AppService.instance.loadPublicCatalog());
      unawaited(AppService.instance.syncAuthenticatedData());
    }
  }

  void _onCategorySelectedFromHome(String category) {
    setState(() {
      _exploreCategory = category;
      _currentIndex = 1; // Pindah ke tab Explore
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(
        onNavigateToExplore: _onCategorySelectedFromHome,
      ),
      ExploreCatalogScreen(
        key: ValueKey(_exploreCategory),
        initialCategory: _exploreCategory,
      ),
      MyCoursesScreen(
        onBackToHome: () {
          setState(() {
            _currentIndex = 0;
          });
        },
      ),
      ProfileScreen(
        onBackToHome: () {
          setState(() {
            _currentIndex = 0;
          });
        },
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        height: 64,
        decoration: const BoxDecoration(
          color: navBgColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_filled, 'Beranda'),
              _buildNavItem(1, Icons.search, 'Explore'),
              _buildNavItem(2, Icons.menu_book_rounded, 'Kursus Saya'),
              _buildNavItem(3, Icons.person, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final bool isSelected = _currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _currentIndex = index;
            if (index == 1 && _exploreCategory != 'Semua') {
              // Jika user tap Explore langsung, reset ke kategori saat ini
            }
          });
        },
        borderRadius: BorderRadius.circular(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? Colors.black : const Color(0xFF222222),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? Colors.black : const Color(0xFF222222),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Alias kompatibilitas
typedef MainNavigation = MainNavigationScreen;

