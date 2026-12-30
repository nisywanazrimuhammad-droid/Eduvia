import 'package:flutter/material.dart';
import '../services/app_service.dart';

/// Halaman Notifikasi EDUVIA terhubung ke `/api/v1/notifications`.
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  static const Color cyanAppBar = Color(0xFF9CE7E9);
  static const Color iconGrey = Color(0xFFB8B5C0);
  static const Color textGrey = Color(0xFF555555);
  static const Color navBgColor = Color(0xFF88E2E5);

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool get _isWidgetTestBinding => WidgetsBinding.instance.runtimeType
      .toString()
      .contains('TestWidgetsFlutterBinding');

  @override
  void initState() {
    super.initState();
    if (!_isWidgetTestBinding) {
      AppService.instance.refreshNotificationsFromApi();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: NotificationScreen.cyanAppBar,
        elevation: 0,
        toolbarHeight: 56,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: AnimatedBuilder(
        animation: AppService.instance,
        builder: (context, _) {
          final items = AppService.instance.notifications;
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.notifications_none_outlined,
                      size: 90,
                      color: NotificationScreen.iconGrey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Kamu belum memiliki notifikasi.\nYuk, mulai belajar dan temukan\nkursus yang sesuai dengan\nminatmu!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: NotificationScreen.textGrey,
                        fontSize: 13,
                        height: 1.45,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final notif = items[index];
              return InkWell(
                onTap: () =>
                    AppService.instance.markNotificationReadSynced(notif.id),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: notif.isRead
                        ? Colors.white
                        : const Color(0xFFE0F7FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: notif.isRead
                          ? Colors.black12
                          : const Color(0xFF9CE7E9),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notif.title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notif.body,
                        style: const TextStyle(
                          fontSize: 12,
                          color: NotificationScreen.textGrey,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: Container(
        height: 64,
        decoration: const BoxDecoration(
          color: NotificationScreen.navBgColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(context, Icons.home_filled, 'Beranda', false,
                onTap: () => Navigator.pop(context)),
            _buildNavItem(context, Icons.search, 'Explore', false,
                onTap: () => Navigator.pop(context)),
            _buildNavItem(
                context, Icons.menu_book_rounded, 'Kursus Saya', false),
            _buildNavItem(context, Icons.person, 'Profile', false),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    IconData icon,
    String label,
    bool isSelected, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 24,
            color: const Color(0xFF1E1E1E),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E1E1E),
            ),
          ),
        ],
      ),
    );
  }
}
