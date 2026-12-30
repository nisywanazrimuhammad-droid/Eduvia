import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/state/app_state.dart';

typedef WithdrawalRecord = WithdrawalItem;

class WithdrawalHistoryScreen extends StatefulWidget {
  const WithdrawalHistoryScreen({super.key});

  @override
  State<WithdrawalHistoryScreen> createState() => _WithdrawalHistoryScreenState();
}

class _WithdrawalHistoryScreenState extends State<WithdrawalHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AppState.instance.isAuthenticated) {
        AppState.instance.refreshWalletAndTransactions().catchError((_) {});
      }
    });
  }

  Future<void> _refresh() async {
    try {
      await AppState.instance.refreshWalletAndTransactions();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat riwayat penarikan: $e'),
            backgroundColor: AppColors.redAlert,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final history = AppState.instance.withdrawalHistory;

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
            title: const Text(
              'Riwayat Penarikan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textHeading,
              ),
            ),
          ),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _refresh,
              color: AppColors.buttonPurple,
              child: history.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 80),
                        Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text(
                              'Belum ada riwayat penarikan dana.',
                              style: TextStyle(
                                color: Color(0xFF6E7191),
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      itemCount: history.length,
                    itemBuilder: (context, index) {
                      final record = history[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFEFEAFD), width: 1.2),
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
                            // Leading: Lingkaran hijau mint lembut + 🏦
                            Container(
                              width: 42,
                              height: 42,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE6FAF3),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Text('🏦', style: TextStyle(fontSize: 20)),
                              ),
                            ),
                            const SizedBox(width: 14),

                            // Middle Column: Tujuan Bank & Status
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    record.title,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textHeading,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    record.date,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF6E7191),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Trailing: Jumlah Penarikan
                            Text(
                              AppState.formatRupiah(record.amount),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textHeading,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
            ),
          ),
        );
      },
    );
  }
}
