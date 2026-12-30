import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/state/app_state.dart';
import '../../../services/api_client.dart';
import 'payout_success_screen.dart';

class PayoutConfirmationScreen extends StatefulWidget {
  final String amount;
  final double? rawAmount;
  final String bankName;
  final String accountNumber;
  final String? destinationAccount;
  final int? bankAccountId;

  const PayoutConfirmationScreen({
    super.key,
    this.amount = '1.000.000',
    this.rawAmount,
    this.bankName = 'BCA',
    this.accountNumber = '1234567890',
    this.destinationAccount,
    this.bankAccountId,
  });

  @override
  State<PayoutConfirmationScreen> createState() =>
      _PayoutConfirmationScreenState();
}

class _PayoutConfirmationScreenState extends State<PayoutConfirmationScreen> {
  bool _isSubmitting = false;

  String _formatAmount(String amt) {
    if (amt.startsWith('Rp')) return amt;
    if (amt.contains('.')) return 'Rp $amt';
    try {
      final parsed = int.parse(amt.replaceAll(RegExp(r'[^0-9]'), ''));
      final str = parsed.toString().replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]}.',
          );
      return 'Rp $str';
    } catch (_) {
      return 'Rp $amt';
    }
  }

  @override
  Widget build(BuildContext context) {
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    String effectiveAmount = widget.amount;
    double? effectiveRawAmount = widget.rawAmount;
    String effectiveBankName = widget.bankName;
    String effectiveAccountNumber = widget.accountNumber;
    String? effectiveDestinationAccount = widget.destinationAccount;
    int? effectiveBankAccountId = widget.bankAccountId;

    if (routeArgs is Map<String, dynamic>) {
      if (routeArgs['amount'] != null) {
        effectiveAmount = routeArgs['amount'].toString();
      }
      if (routeArgs['rawAmount'] is double) {
        effectiveRawAmount = routeArgs['rawAmount'] as double;
      }
      if (routeArgs['bankName'] != null) {
        effectiveBankName = routeArgs['bankName'].toString();
      }
      if (routeArgs['accountNumber'] != null) {
        effectiveAccountNumber = routeArgs['accountNumber'].toString();
      }
      if (routeArgs['destinationAccount'] != null) {
        effectiveDestinationAccount = routeArgs['destinationAccount'].toString();
      }
      if (routeArgs['bankAccountId'] is int) {
        effectiveBankAccountId = routeArgs['bankAccountId'] as int;
      }
    }

    final displayAmount = _formatAmount(effectiveAmount);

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
          'Konfirmasi Penarikan',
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
            // Kartu Rincian Transfer
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              padding: const EdgeInsets.all(20),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFEFEAFD), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Label Jumlah Transfer
                  const Text(
                    'Jumlah Transfer:',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6E7191),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Nilai Nominal Transfer Ungu Solid #5B43EA
                  Text(
                    displayAmount,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.buttonPurple,
                    ),
                  ),

                  const SizedBox(height: 16),
                  const Divider(color: Color(0xFFF0EDFD), thickness: 1),
                  const SizedBox(height: 16),

                  // Baris 1: Rekening
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Rekening:',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textHeading,
                        ),
                      ),
                      Text(
                        '$effectiveBankName - $effectiveAccountNumber',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textHeading,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Baris 2: Biaya Admin
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        'Biaya Admin:',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textHeading,
                        ),
                      ),
                      Text(
                        'Gratis (Rp 0)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Tombol: Tarik Dana Sekarang
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSubmitting
                      ? null
                      : () async {
                          final double numVal = effectiveRawAmount ??
                              double.tryParse(effectiveAmount.replaceAll(
                                  RegExp(r'[^0-9]'), '')) ??
                              1000000.0;
                          final String accountTitle =
                              effectiveDestinationAccount ??
                                  '$effectiveBankName - $effectiveAccountNumber';

                          if (AppState.instance.isAuthenticated &&
                              effectiveBankAccountId != null) {
                            setState(() => _isSubmitting = true);
                            try {
                              await AppState.instance.withdrawOnApi(
                                bankAccountId: effectiveBankAccountId,
                                amount: numVal,
                                description: 'Penarikan Dana ke $accountTitle',
                              );
                            } on ApiException catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(e.message),
                                    backgroundColor: AppColors.redAlert,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                                setState(() => _isSubmitting = false);
                              }
                              return;
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        'Gagal memproses penarikan dana: $e'),
                                    backgroundColor: AppColors.redAlert,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                                setState(() => _isSubmitting = false);
                              }
                              return;
                            }
                            if (mounted) {
                              setState(() => _isSubmitting = false);
                            }
                          } else {
                            // Mode offline / widget test
                            final success =
                                AppState.instance.withdraw(numVal, accountTitle);

                            if (!success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text(
                                      'Saldo tidak mencukupi untuk melakukan penarikan.'),
                                  backgroundColor: AppColors.redAlert,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                ),
                              );
                              return;
                            }
                          }

                          if (!context.mounted) return;
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PayoutSuccessScreen(
                                amount: displayAmount,
                                recipientInfo:
                                    '$effectiveBankName ${AppState.instance.currentUserName}',
                              ),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Tarik Dana Sekarang',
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
  }
}
