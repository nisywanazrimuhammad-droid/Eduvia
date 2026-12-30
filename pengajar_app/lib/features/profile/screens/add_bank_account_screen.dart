import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/api_client.dart';

class AddBankAccountScreen extends StatefulWidget {
  const AddBankAccountScreen({super.key});

  @override
  State<AddBankAccountScreen> createState() => _AddBankAccountScreenState();
}

class _AddBankAccountScreenState extends State<AddBankAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _bankTypeController;
  late final TextEditingController _accountNumberController;
  late final TextEditingController _accountOwnerController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _bankTypeController = TextEditingController(text: 'Bank Mandiri');
    _accountNumberController = TextEditingController();
    _accountOwnerController = TextEditingController();
  }

  @override
  void dispose() {
    _bankTypeController.dispose();
    _accountNumberController.dispose();
    _accountOwnerController.dispose();
    super.dispose();
  }

  Future<void> _submitAccount() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? true)) return;

    if (AppState.instance.isAuthenticated) {
      final bankName = _bankTypeController.text.trim();
      final accNumber = _accountNumberController.text.trim();
      final owner = _accountOwnerController.text.trim();

      if (bankName.isEmpty || accNumber.length < 5 || owner.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Harap lengkapi nama bank, nomor rekening, dan pemilik.'),
            backgroundColor: AppColors.redAlert,
          ),
        );
        return;
      }

      final lowerBank = bankName.toLowerCase();
      final accType = (lowerBank.contains('gopay') ||
              lowerBank.contains('ovo') ||
              lowerBank.contains('dana') ||
              lowerBank.contains('shopee'))
          ? 'ewallet'
          : 'bank';

      setState(() => _isSaving = true);
      try {
        await AppState.instance.createBankAccountOnApi(
          bankName: bankName,
          accountNumber: accNumber,
          accountHolder: owner,
          accountType: accType,
        );
      } on ApiException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message), backgroundColor: AppColors.redAlert),
          );
          setState(() => _isSaving = false);
        }
        return;
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menyimpan rekening baru: $e'),
              backgroundColor: AppColors.redAlert,
            ),
          );
          setState(() => _isSaving = false);
        }
        return;
      }
      if (mounted) setState(() => _isSaving = false);
    }

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/account_verified_success');
  }

  @override
  Widget build(BuildContext context) {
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
          'Tambah Rekening Baru',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Label 1: Jenis Pembayaran
                      const Text(
                        'Jenis Pembayaran',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textHeading,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _bankTypeController,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textHeading,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Pilih Bank / E-Wallet',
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

                      const SizedBox(height: 20),

                      // Label 2: Nomor Rekening / No HP
                      const Text(
                        'Nomor Rekening / No HP',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textHeading,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _accountNumberController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textHeading,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Contoh: 1234567890',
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

                      const SizedBox(height: 20),

                      // Label 3: Nama Pemilik Akun
                      const Text(
                        'Nama Pemilik Akun',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textHeading,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _accountOwnerController,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textHeading,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Harus sesuai KTP pengajar',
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
              ),
            ),

            // Sticky Bottom Button
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _submitAccount,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonPurple,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Simpan Rekening Baru',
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
  }
}

