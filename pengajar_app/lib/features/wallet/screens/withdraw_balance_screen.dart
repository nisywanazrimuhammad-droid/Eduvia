import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/state/app_state.dart';
import 'payout_confirmation_screen.dart';

class WithdrawBalanceScreen extends StatefulWidget {
  final String currentBalance;

  const WithdrawBalanceScreen({
    super.key,
    this.currentBalance = 'Rp 2.450.000',
  });

  @override
  State<WithdrawBalanceScreen> createState() => _WithdrawBalanceScreenState();
}

class _WithdrawBalanceScreenState extends State<WithdrawBalanceScreen> {
  final TextEditingController _amountController = TextEditingController(text: '1000000');
  int _selectedBankIndex = 0; // 0: Primary / BCA, 1: Secondary / Mandiri

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AppState.instance.isAuthenticated &&
          AppState.instance.bankAccounts.isEmpty) {
        AppState.instance.refreshWalletAndTransactions().catchError((_) {});
      }
    });
  }

  Map<String, dynamic>? get _primaryApiAccount {
    final accounts = AppState.instance.bankAccounts;
    if (accounts.isEmpty) return null;
    return accounts.cast<Map<String, dynamic>?>().firstWhere(
          (a) => a?['is_primary'] == true,
          orElse: () => accounts.first,
        );
  }

  String _accountCardLabel(Map<String, dynamic>? apiAcc) {
    if (apiAcc == null) {
      return _selectedBankIndex == 0
          ? 'Bank BCA — 1234****3456'
          : 'Bank Mandiri — 9876****1098';
    }
    final bank = apiAcc['bank_name']?.toString() ?? 'Bank';
    final num = apiAcc['account_number']?.toString() ?? '-';
    final masked = num.length > 4
        ? '${num.substring(0, 4)}****${num.substring(num.length - 4)}'
        : num;
    return '$bank — $masked';
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _navigateToConfirmation() {
    final rawInput = _amountController.text.trim();
    final cleanInput = rawInput.replaceAll(RegExp(r'[^0-9]'), '');
    final double amountVal = double.tryParse(cleanInput) ?? 1000000.0;

    if (amountVal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Masukkan nominal penarikan yang valid!'),
          backgroundColor: AppColors.redAlert,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    if (amountVal > AppState.instance.currentBalance) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Saldo tidak mencukupi untuk melakukan penarikan.'),
          backgroundColor: AppColors.redAlert,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final apiAcc = AppState.instance.isAuthenticated ? _primaryApiAccount : null;
    if (AppState.instance.isAuthenticated && apiAcc == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap tambahkan rekening tujuan terlebih dahulu.'),
          backgroundColor: AppColors.redAlert,
        ),
      );
      return;
    }

    final String selectedAccount = apiAcc != null
        ? _accountCardLabel(apiAcc)
        : (_selectedBankIndex == 0
            ? 'Bank BCA — 1234****3456'
            : 'Bank Mandiri — 9876****1098');
    final String bankName = apiAcc != null
        ? (apiAcc['bank_name']?.toString() ?? 'Bank')
        : (_selectedBankIndex == 0 ? 'BCA' : 'Mandiri');
    final String accountNumber = apiAcc != null
        ? (apiAcc['account_number']?.toString() ?? '-')
        : (_selectedBankIndex == 0 ? '1234567890' : '9876543210');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PayoutConfirmationScreen(
          amount: AppState.formatRupiah(amountVal),
          rawAmount: amountVal,
          bankName: bankName,
          accountNumber: accountNumber,
          destinationAccount: selectedAccount,
          bankAccountId: (apiAcc?['id'] as num?)?.toInt(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final displayBalance = widget.currentBalance != 'Rp 2.450.000'
            ? widget.currentBalance
            : AppState.formatRupiah(AppState.instance.currentBalance);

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
              'Setor Tunai',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textHeading,
              ),
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Card Saldo Ungu (Solid #5B43EA)
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          padding: const EdgeInsets.all(18),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.buttonPurple,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Saldo Tersedia',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                displayBalance,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                    const SizedBox(height: 16),

                    // Label 1: Nominal Penarikan (Rp)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nominal Penarikan (Rp)',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textHeading,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textHeading,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Contoh: 1000000',
                              hintStyle: const TextStyle(color: AppColors.authHint, fontSize: 14),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFFE2DDFE), width: 1.2),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: AppColors.buttonPurple, width: 1.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Label 2: Pilih Rekening Tujuan
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pilih Rekening Tujuan',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textHeading,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Box Rekening Terpilih (Border #5B43EA)
                          InkWell(
                            onTap: () {
                              setState(() {
                                _selectedBankIndex = 0;
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _selectedBankIndex == 0
                                      ? AppColors.buttonPurple
                                      : const Color(0xFFE2DDFE),
                                  width: _selectedBankIndex == 0 ? 1.5 : 1.2,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _accountCardLabel(
                                      AppState.instance.isAuthenticated
                                          ? _primaryApiAccount
                                          : null,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textHeading,
                                    ),
                                  ),
                                  if (_selectedBankIndex == 0)
                                    const Icon(
                                      Icons.check_rounded,
                                      color: AppColors.buttonPurple,
                                      size: 20,
                                    ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          // Box Opsi Tambahan: "+ Pilih Rekening Lain"
                          InkWell(
                            onTap: () {
                              Navigator.pushNamed(context, '/bank_wallet_list');
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFE2DDFE), width: 1.2),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: const [
                                  Text(
                                    '+ Pilih Rekening Lain',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF6E7191),
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: Color(0xFF6E7191),
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Tombol Sticky Bawah: "Lanjut Konfirmasi"
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _navigateToConfirmation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Lanjut Konfirmasi',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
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
}

