import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../data/dummy_repository.dart';

class WithdrawDialog {
  static void show(BuildContext context, {required VoidCallback onSuccess}) {
    final repository = ClassroomRepository.instance;
    final wallet = repository.wallet;
    final amountCtrl = TextEditingController();
    final accountCtrl = TextEditingController(text: wallet.accountNumber);
    final holderCtrl = TextEditingController(text: wallet.accountHolder);
    String selectedBank = 'BCA';
    String? errorText;

    String formatRp(double amt) {
      final val = amt.round().toString();
      final buf = StringBuffer();
      int cnt = 0;
      for (int i = val.length - 1; i >= 0; i--) {
        buf.write(val[i]);
        cnt++;
        if (cnt % 3 == 0 && i != 0) buf.write('.');
      }
      return 'Rp ${buf.toString().split('').reversed.join('')}';
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.account_balance_wallet_rounded, color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tarik Dana Honor Pengajar',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            Text(
                              'Pencairan dana langsung ke rekening bank Anda',
                              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Saldo Tersedia Saat Ini:',
                            style: TextStyle(fontSize: 12.5, color: AppColors.textGrey),
                          ),
                          Text(
                            formatRp(wallet.currentBalance),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    const Text(
                      'Pilih Rekening Bank Tujuan',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['BCA', 'Mandiri', 'BNI', 'BRI', 'BSI'].map((bank) {
                          final isSelected = selectedBank == bank;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text('Bank $bank'),
                              selected: isSelected,
                              onSelected: (val) {
                                if (val) setModalState(() => selectedBank = bank);
                              },
                              selectedColor: AppColors.primary,
                              backgroundColor: Colors.white,
                              side: BorderSide(
                                color: isSelected ? AppColors.primary : AppColors.border,
                              ),
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? Colors.white : AppColors.textDark,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Nomor Rekening',
                            hint: '8830192831',
                            controller: accountCtrl,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextField(
                            label: 'Atas Nama Rekening',
                            hint: 'Nama Lengkap Dosen',
                            controller: holderCtrl,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Nominal Penarikan (Rp) *',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textDark),
                        ),
                        GestureDetector(
                          onTap: () {
                            setModalState(() {
                              amountCtrl.text = wallet.currentBalance.round().toString();
                              errorText = null;
                            });
                          },
                          child: const Text(
                            'Tarik Semua',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) {
                        if (errorText != null) {
                          setModalState(() => errorText = null);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Contoh: 1000000',
                        hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textLightGrey),
                        prefixText: 'Rp ',
                        prefixStyle: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark),
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        errorText: errorText,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Row(
                      children: [500000, 1000000, 2000000].map((amt) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () {
                              setModalState(() {
                                amountCtrl.text = amt.toString();
                                errorText = null;
                              });
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                formatRp(amt.toDouble()),
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 22),

                    CustomButton(
                      text: 'Konfirmasi Penarikan',
                      onPressed: () {
                        final amtVal = double.tryParse(amountCtrl.text.trim());
                        if (amtVal == null || amtVal <= 0) {
                          setModalState(() {
                            errorText = 'Nominal penarikan tidak valid.';
                          });
                          return;
                        }
                        if (amtVal > wallet.currentBalance) {
                          setModalState(() {
                            errorText = 'Saldo tidak mencukupi untuk penarikan ini.';
                          });
                          return;
                        }

                        final success = repository.withdrawWallet(
                          amtVal,
                          selectedBank,
                          accountCtrl.text.trim().isNotEmpty ? accountCtrl.text.trim() : 'Rekening Bank',
                        );

                        if (success) {
                          onSuccess();
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                  const SizedBox(width: 8),
                                  Text('Penarikan ${formatRp(amtVal)} berhasil diproses!'),
                                ],
                              ),
                              backgroundColor: AppColors.primaryDark,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

