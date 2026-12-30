import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';

class BankWalletListScreen extends StatefulWidget {
  const BankWalletListScreen({super.key});

  @override
  State<BankWalletListScreen> createState() => _BankWalletListScreenState();
}

class _BankWalletListScreenState extends State<BankWalletListScreen> {
  int _selectedAccountIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AppState.instance.isAuthenticated) {
        AppState.instance.refreshWalletAndTransactions().catchError((_) {});
      }
    });
  }

  Future<void> _refreshAccounts() async {
    try {
      await AppState.instance.refreshWalletAndTransactions();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat daftar rekening: $e'),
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
        final apiAccounts = AppState.instance.bankAccounts;
        return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textHeading),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Rekening Pencairan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppColors.buttonPurple, size: 24),
            tooltip: 'Tambah Rekening',
            onPressed: () {
              Navigator.pushNamed(context, '/add_bank_account');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshAccounts,
                color: AppColors.buttonPurple,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  children: [
                    if (AppState.instance.isLoadingWallet)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: LinearProgressIndicator(
                          minHeight: 2.5,
                          color: AppColors.buttonPurple,
                          backgroundColor: Color(0xFFF0EDFD),
                        ),
                      ),
                    if (AppState.instance.isAuthenticated && apiAccounts.isNotEmpty)
                      ...apiAccounts.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final acc = entry.value;
                        final accountId = (acc['id'] as num?)?.toInt();
                        final bankName = acc['bank_name']?.toString() ?? 'BANK';
                        final accNum = acc['account_number']?.toString() ?? '-';
                        final holder = acc['account_holder']?.toString() ?? '';
                        final isPrimary = acc['is_primary'] == true;
                        final type = acc['account_type']?.toString() ?? 'bank';
                        final label =
                            '${isPrimary ? 'Utama' : (type == 'ewallet' ? 'E-Wallet' : 'Sekunder')} • $holder';
                        final upper = bankName.toUpperCase();
                        final badgeBg = upper.contains('MANDIRI')
                            ? const Color(0xFFFEF3C7)
                            : (type == 'ewallet'
                                ? const Color(0xFFE0F2FE)
                                : const Color(0xFFEBF5FF));
                        final badgeTextColor = upper.contains('MANDIRI')
                            ? const Color(0xFFD97706)
                            : (type == 'ewallet'
                                ? const Color(0xFF0284C7)
                                : const Color(0xFF2563EB));

                        return _buildAccountCard(
                          index: idx,
                          isSelectedOverride: isPrimary,
                          badgeText: bankName,
                          badgeBgColor: badgeBg,
                          badgeTextColor: badgeTextColor,
                          accountNumber: accNum,
                          accountLabel: label,
                          onSelect: accountId != null
                              ? () async {
                                  final messenger =
                                      ScaffoldMessenger.of(context);
                                  try {
                                    await AppState.instance
                                        .setPrimaryBankAccountOnApi(accountId);
                                  } catch (e) {
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            'Gagal menjadikan rekening utama: $e'),
                                        backgroundColor: AppColors.redAlert,
                                      ),
                                    );
                                  }
                                }
                              : null,
                        );
                      })
                    else if (AppState.instance.isAuthenticated &&
                        !AppState.instance.isLoadingWallet)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(
                          child: Text(
                            'Belum ada rekening pencairan tersimpan.',
                            style: TextStyle(
                              color: Color(0xFF6E7191),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      )
                    else ...[
                      // Card 1: BCA (Utama / Terpilih)
                      _buildAccountCard(
                        index: 0,
                        badgeText: 'BCA',
                        badgeBgColor: const Color(0xFFEBF5FF),
                        badgeTextColor: const Color(0xFF2563EB),
                        accountNumber: '1234 5678 9012',
                        accountLabel: 'Utama • Bu Ananda',
                      ),

                      // Card 2: MANDIRI
                      _buildAccountCard(
                        index: 1,
                        badgeText: 'MANDIRI',
                        badgeBgColor: const Color(0xFFFEF3C7),
                        badgeTextColor: const Color(0xFFD97706),
                        accountNumber: '9876 5432 1098',
                        accountLabel: 'Sekunder • Bu Ananda',
                      ),

                      // Card 3: GOPAY
                      _buildAccountCard(
                        index: 2,
                        badgeText: 'GOPAY',
                        badgeBgColor: const Color(0xFFE0F2FE),
                        badgeTextColor: const Color(0xFF0284C7),
                        accountNumber: '0812-3456-7890',
                        accountLabel: 'E-Wallet • Bu Ananda',
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Sticky Bottom Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/add_bank_account');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonPurple,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    '+ Tambah Rekening / E-Wallet',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
      },
    );
  }

  Widget _buildAccountCard({
    required int index,
    required String badgeText,
    required Color badgeBgColor,
    required Color badgeTextColor,
    required String accountNumber,
    required String accountLabel,
    bool? isSelectedOverride,
    VoidCallback? onSelect,
  }) {
    final isSelected = isSelectedOverride ?? (_selectedAccountIndex == index);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: onSelect ??
            () {
              setState(() {
                _selectedAccountIndex = index;
              });
            },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? AppColors.buttonPurple : const Color(0xFFEFEAFD),
              width: isSelected ? 1.5 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row Atas: Pill Badge + (Optional Checkmark)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeBgColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: badgeTextColor,
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(
                      Icons.check_rounded,
                      color: AppColors.textHeading,
                      size: 20,
                    ),
                ],
              ),
              const SizedBox(height: 10),

              // Nomor Rekening
              Text(
                accountNumber,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textHeading,
                ),
              ),
              const SizedBox(height: 4),

              // Label Akun
              Text(
                accountLabel,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6E7191),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

