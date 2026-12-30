import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_illustrations.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  int _selectedTabIndex = 0;
  bool _showEmptyState = false;

  final List<String> _tabs = [
    'Semua',
    'Transaksi (Cuan)',
    'Diskusi Siswa',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AppState.instance.isAuthenticated) {
        _refreshNotifications();
      }
    });
  }

  String? get _categoryFilter {
    switch (_selectedTabIndex) {
      case 1:
        return 'transaction';
      case 2:
        return 'discussion';
      default:
        return null;
    }
  }

  Future<void> _refreshNotifications() async {
    try {
      await AppState.instance.refreshNotifications(category: _categoryFilter);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat notifikasi: $e'),
            backgroundColor: AppColors.redAlert,
          ),
        );
      }
    }
  }

  String get _appBarTitle {
    switch (_selectedTabIndex) {
      case 1:
        return 'Transaksi Masuk';
      case 2:
        return 'Diskusi Siswa';
      default:
        return 'Notifikasi';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textHeading),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _appBarTitle,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
        actions: [
          IconButton(
            tooltip: _showEmptyState ? 'Tampilkan Notifikasi' : 'Kosongkan Notifikasi',
            icon: Icon(
              _showEmptyState ? Icons.refresh_rounded : Icons.mark_email_read_outlined,
              color: AppColors.buttonPurple,
              size: 22,
            ),
            onPressed: () async {
              if (AppState.instance.isAuthenticated) {
                final messenger = ScaffoldMessenger.of(context);
                try {
                  await AppState.instance.markAllNotificationsReadOnApi();
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Semua notifikasi ditandai sudah dibaca.'),
                      backgroundColor: Color(0xFF10B981),
                    ),
                  );
                } catch (e) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text('Gagal menandai notifikasi: $e'),
                      backgroundColor: AppColors.redAlert,
                    ),
                  );
                }
              } else {
                setState(() {
                  _showEmptyState = !_showEmptyState;
                });
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),

          // Horizontal Filter Tabs (Pill Buttons)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: List.generate(_tabs.length, (index) {
                final isSelected = _selectedTabIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedTabIndex = index;
                      });
                      if (AppState.instance.isAuthenticated) {
                        _refreshNotifications();
                      }
                    },
                    borderRadius: BorderRadius.circular(24),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.buttonPurple : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isSelected ? AppColors.buttonPurple : AppColors.authBorder,
                          width: 1.2,
                        ),
                      ),
                      child: Text(
                        _tabs[index],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.textSubtitle,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 16),

          // List Notifikasi atau Empty State
          Expanded(
            child: ListenableBuilder(
              listenable: AppState.instance,
              builder: (context, _) {
                if (AppState.instance.isAuthenticated) {
                  final apiItems = AppState.instance.notificationItems;
                  return Column(
                    children: [
                      if (AppState.instance.isLoadingNotifications)
                        const LinearProgressIndicator(
                          minHeight: 2.5,
                          color: AppColors.buttonPurple,
                          backgroundColor: Color(0xFFF0EDFD),
                        ),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: _refreshNotifications,
                          color: AppColors.buttonPurple,
                          child: apiItems.isEmpty
                              ? ListView(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  children: [_buildEmptyState()],
                                )
                              : ListView.builder(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  itemCount: apiItems.length,
                                  itemBuilder: (context, idx) {
                                    final item = apiItems[idx];
                                    final cat =
                                        item['category']?.toString() ?? 'general';
                                    final isRead = item['is_read'] == true;
                                    final id = (item['id'] as num?)?.toInt();
                                    return InkWell(
                                      onTap: () {
                                        if (id != null && !isRead) {
                                          AppState.instance
                                              .markNotificationReadOnApi(id);
                                        }
                                      },
                                      borderRadius: BorderRadius.circular(14),
                                      child: Opacity(
                                        opacity: isRead ? 0.72 : 1.0,
                                        child: _buildNotificationCard(
                                          icon: _iconForCategory(cat),
                                          title:
                                              item['title']?.toString() ?? '',
                                          subtitle:
                                              item['body']?.toString() ?? '',
                                          time: AppState.formatDateLabel(
                                            item['sent_at']?.toString(),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                    ],
                  );
                }

                return _showEmptyState
                    ? _buildEmptyState()
                    : _buildNotificationList();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconForCategory(String category) {
    if (category == 'transaction') {
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFFEF9E7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(child: MoneyBagIllustration(size: 26)),
      );
    }
    if (category == 'discussion' || category == 'message') {
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F0FD),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.chat_bubble_outline_rounded,
            color: AppColors.buttonPurple, size: 20),
      );
    }
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFEBF3FE),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.notifications_active_rounded,
          color: Color(0xFF2F80ED), size: 22),
    );
  }

  Widget _buildNotificationList() {
    List<Widget> items = [];

    if (_selectedTabIndex == 0) {
      // Tab "Semua"
      items = [
        _buildNotificationCard(
          icon: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFEBF3FE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.people_alt_rounded, color: Color(0xFF2F80ED), size: 22),
          ),
          title: 'Pelajar Baru',
          subtitle: '5 pelajar baru mendaftar kursus Web',
          time: '2 jam lalu',
        ),
        _buildNotificationCard(
          icon: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF9E7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: MoneyBagIllustration(size: 26),
            ),
          ),
          title: 'Pendapatan Masuk',
          subtitle: 'Rp 199.000 dari pembelian kursus Python',
          time: '4 jam lalu',
        ),
      ];
    } else if (_selectedTabIndex == 1) {
      // Tab "Transaksi (Cuan)"
      items = [
        _buildNotificationCard(
          icon: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF9E7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: MoneyBagIllustration(size: 26),
            ),
          ),
          title: '+Rp 199.000 (Lunas)',
          subtitle: 'Siswa Ani Lestari membeli Pemrograman Web',
          time: 'Hari ini, 10:15',
        ),
        _buildNotificationCard(
          icon: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF9E7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: MoneyBagIllustration(size: 26),
            ),
          ),
          title: '+Rp 199.000 (Lunas)',
          subtitle: 'Siswa Budi Santoso membeli Pemrograman Python',
          time: 'Kemarin, 16:40',
        ),
      ];
    } else {
      // Tab "Diskusi Siswa"
      items = [
        _buildNotificationCard(
          icon: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F0FD),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.buttonPurple, size: 20),
          ),
          title: 'Pertanyaan Baru: Flexbox',
          subtitle: 'Rian bertanya di modul 3 Pemrograman Web',
          time: '1 jam lalu • Belum dibalas',
        ),
      ];
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: items,
    );
  }

  Widget _buildNotificationCard({
    required Widget icon,
    required String title,
    required String subtitle,
    required String time,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          icon,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textHeading,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSubtitle,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFA0A3BD),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE2DDFE),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF9E7),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: GoldenBellIllustration(size: 32),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Tidak Ada Notifikasi',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textHeading,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Semua pembaruan siswa dan transaksi kursusmu sudah terbaca rapi.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSubtitle,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

