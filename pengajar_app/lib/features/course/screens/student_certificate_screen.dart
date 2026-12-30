import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_illustrations.dart';
import '../../../services/api_client.dart';

class StudentCertificateScreen extends StatefulWidget {
  final String recipientName;
  final String courseTitle;
  final int? enrollmentId;
  final String? certificateCode;

  const StudentCertificateScreen({
    super.key,
    this.recipientName = 'Budi Santoso',
    this.courseTitle = 'Pemrograman Web Dasar',
    this.enrollmentId,
    this.certificateCode,
  });

  @override
  State<StudentCertificateScreen> createState() =>
      _StudentCertificateScreenState();
}

class _StudentCertificateScreenState extends State<StudentCertificateScreen> {
  String? _certificateCode;
  bool _isIssuing = false;

  @override
  void initState() {
    super.initState();
    _certificateCode = widget.certificateCode;
    if (AppState.instance.isAuthenticated &&
        widget.enrollmentId != null &&
        (_certificateCode == null || _certificateCode!.isEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ensureCertificate());
    }
  }

  Future<void> _ensureCertificate() async {
    if (_isIssuing || widget.enrollmentId == null) return;
    setState(() => _isIssuing = true);
    try {
      final result =
          await AppState.instance.issueCertificateOnApi(widget.enrollmentId!);
      if (mounted) {
        setState(() {
          _certificateCode = result['certificate_code']?.toString();
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.redAlert),
        );
      }
    } catch (_) {
      // Abaikan jika gagal memuat otomatis
    } finally {
      if (mounted) setState(() => _isIssuing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textHeading),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Sertifikat Kelulusan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFEFEAFD), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF5B43EA).withValues(alpha: 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Ikon Toga Wisuda 3D
                  const Center(
                    child: GraduationCapIllustration(size: 64),
                  ),
                  const SizedBox(height: 16),

                  // Judul Sertifikat
                  const Text(
                    'CERTIFICATE OF COMPLETION',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      color: AppColors.textHeading,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Teks Pengantar
                  const Text(
                    'Diberikan secara resmi kepada:',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6E7191),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Nama Penerima
                  Text(
                    widget.recipientName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.buttonPurple,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Deskripsi Kursus
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'Telah berhasil menuntaskan seluruh kurikulum kursus ${widget.courseTitle}.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: Color(0xFF6E7191),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Footer Badge: Verified by EduVia Partner
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6F8EE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          '✓ ',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF10B981),
                          ),
                        ),
                        Text(
                          'Verified by EduVia Partner',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_isIssuing) ...[
                    const SizedBox(height: 12),
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.buttonPurple,
                      ),
                    ),
                  ] else if (_certificateCode != null &&
                      _certificateCode!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Kode: $_certificateCode',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6E7191),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

