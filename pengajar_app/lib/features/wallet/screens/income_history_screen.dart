import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import 'withdraw_balance_screen.dart';

class IncomeTransaction {
  final String title;
  final String timestamp;
  final String amount;

  const IncomeTransaction({
    required this.title,
    required this.timestamp,
    required this.amount,
  });
}

class IncomeHistoryScreen extends StatefulWidget {
  const IncomeHistoryScreen({super.key});

  static const List<IncomeTransaction> defaultTransactions = [
    IncomeTransaction(
      title: 'Budi — Web',
      timestamp: '03 Nov, 09:15',
      amount: '+Rp 199.000',
    ),
    IncomeTransaction(
      title: 'Ani — Python',
      timestamp: '02 Nov, 14:30',
      amount: '+Rp 199.000',
    ),
    IncomeTransaction(
      title: 'Rian — Mobile',
      timestamp: '01 Nov, 11:20',
      amount: '+Rp 199.000',
    ),
  ];

  @override
  State<IncomeHistoryScreen> createState() => _IncomeHistoryScreenState();
}

class _IncomeHistoryScreenState extends State<IncomeHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AppState.instance.isAuthenticated) {
        _refreshTransactions();
      }
    });
  }

  Future<void> _refreshTransactions() async {
    try {
      await AppState.instance.refreshWalletAndTransactions();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat riwayat pemasukan: $e'),
            backgroundColor: AppColors.redAlert,
          ),
        );
      }
    }
  }

  List<IncomeTransaction> get _resolvedTransactions {
    if (!AppState.instance.isAuthenticated) {
      return IncomeHistoryScreen.defaultTransactions;
    }

    return AppState.instance.incomeTransactions.map((tx) {
      final amountVal = (tx['amount'] as num?)?.toDouble() ?? 0.0;
      return IncomeTransaction(
        title: tx['description']?.toString() ?? 'Pemasukan Kelas',
        timestamp: AppState.formatDateLabel(tx['created_at']?.toString()),
        amount: '+${AppState.formatRupiah(amountVal)}',
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final items = _resolvedTransactions;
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
          'Transaksi Masuk',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const WithdrawBalanceScreen()),
              );
            },
            child: const Text(
              'Tarik',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.buttonPurple,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshTransactions,
          color: AppColors.buttonPurple,
          child: items.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 80),
                    Center(
                      child: Text(
                        'Belum ada riwayat transaksi masuk.',
                        style: TextStyle(color: Color(0xFF6E7191), fontSize: 14),
                      ),
                    ),
                  ],
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final tx = items[index];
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
                  // Leading: Lingkaran kuning muda #FFF9E6 + kantong uang 💰
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFF9E6),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text('💰', style: TextStyle(fontSize: 20)),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Middle Column: Judul & Waktu
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textHeading,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tx.timestamp,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6E7191),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Trailing: Hijau emerald tebal +Rp 199.000 (#10B981)
                  Text(
                    tx.amount,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF10B981),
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

