import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../services/api_client.dart';
import '../services/app_service.dart';
import '../services/live_class_launcher.dart';
import '../services/student_api_service.dart';
import '../services/user_session.dart';
import '../widgets/course_thumbnail.dart';
import 'payment_success_screen.dart';
import 'main_navigation_screen.dart';

/// Model metode pembayaran untuk Check out
class PaymentMethodOption {
  final String id;
  final String name;
  final Widget logo;

  const PaymentMethodOption({
    required this.id,
    required this.name,
    required this.logo,
  });
}

/// Halaman Buat Pesanan / Check Out EDUVIA
/// Mengimplementasikan seluruh 7 Frame Figma:
/// - Frame 1: Pop-up validasi "Harap Pilih Metode Pembayaran Terlebih Dahulu"
/// - Frame 2: Tampilan awal Check out (belum ada metode pembayaran terpilih)
/// - Frame 3: Metode 1 (Bank BCA) terpilih (highlight cyan #9CE7E9)
/// - Frame 4: Metode 2 (BSI) terpilih (highlight cyan #9CE7E9)
/// - Frame 5: Metode 3 (Bayar di Tempat COD) terpilih (highlight cyan #9CE7E9)
/// - Frame 6: Metode 4 (QRIS) terpilih (highlight cyan #9CE7E9)
/// - Frame 7: Metode 5 (Bank Mandiri) terpilih (highlight cyan #9CE7E9)
class CheckoutScreen extends StatefulWidget {
  final CartCourseItem? courseItem;
  final Course? course;
  final int? initialMethodIndex;
  final bool showBottomNav;

  const CheckoutScreen({
    super.key,
    this.courseItem,
    this.course,
    this.initialMethodIndex,
    this.showBottomNav = true,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int? _selectedMethodIndex;
  late final CartCourseItem _displayedCourse;
  bool _isProcessingPayment = false;

  // Opsi pengiriman modul cetak (RajaOngkir)
  bool _sendPhysicalModule = false;
  bool _isCheckingOngkir = false;
  String _selectedCourier = 'jne';
  final TextEditingController _cityController =
      TextEditingController(text: 'Bandung');
  final TextEditingController _recipientNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  List<ShippingServiceOption> _shippingOptions = [];
  ShippingServiceOption? _selectedShipping;

  static const Color cyanAppBar = Color(0xFF9CE7E9);
  static const Color cyanSelectedCard = Color(0xFF9CE7E9);
  static const Color priceColor = Color(0xFF520BE1);
  static const Color redPayButton = Color(0xFFF52427);
  static const Color navBgColor = Color(0xFF88E2E5);

  // Daftar 5 Metode Pembayaran sesuai spesifikasi Figma
  final List<PaymentMethodOption> _paymentMethods = [
    // 1. Bank BCA
    PaymentMethodOption(
      id: 'bca',
      name: 'Bank BCA',
      logo: const Text(
        'BCA',
        style: TextStyle(
          color: Color(0xFF0060AF),
          fontWeight: FontWeight.w900,
          fontSize: 13,
          letterSpacing: 0.5,
        ),
      ),
    ),
    // 2. Bank Syariah Indonesia (BSI)
    PaymentMethodOption(
      id: 'bsi',
      name: 'Bank Syariah Indonesia (BSI)',
      logo: const Text(
        'BSI',
        style: TextStyle(
          color: Color(0xFF00A39D),
          fontWeight: FontWeight.bold,
          fontSize: 13,
          letterSpacing: 0.5,
        ),
      ),
    ),
    // 3. Bayar di Tempat COD
    PaymentMethodOption(
      id: 'cod',
      name: 'Bayar di Tempat COD',
      logo: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE53935), width: 1.2),
        ),
        child: const Text(
          'COD',
          style: TextStyle(
            color: Color(0xFFE53935),
            fontWeight: FontWeight.bold,
            fontSize: 9.5,
          ),
        ),
      ),
    ),
    // 4. QRIS
    PaymentMethodOption(
      id: 'qris',
      name: 'QRIS',
      logo: const Text(
        'QRIS',
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w900,
          fontSize: 12,
          letterSpacing: 0.5,
        ),
      ),
    ),
    // 5. Bank Mandiri
    PaymentMethodOption(
      id: 'mandiri',
      name: 'Bank Mandiri',
      logo: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'mandiri',
            style: TextStyle(
              color: Color(0xFF003D79),
              fontWeight: FontWeight.bold,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(width: 2),
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Color(0xFFFFB700),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedMethodIndex = widget.initialMethodIndex;
    _recipientNameController.text = UserSession.instance.namaMahasiswa == 'Eduvia'
        ? ''
        : UserSession.instance.namaMahasiswa;

    // Menentukan kursus yang ditampilkan (dengan fallback default ke Frame 1 Pemrograman Mobile)
    if (widget.course != null) {
      _displayedCourse = CartCourseItem.fromCourse(widget.course!);
    } else if (widget.courseItem != null) {
      _displayedCourse = widget.courseItem!;
    } else if (AppService.instance.cartItems.isNotEmpty) {
      _displayedCourse = CartCourseItem.fromCourse(AppService.instance.cartItems.first);
    } else {
      _displayedCourse = CartCourseItem.defaultCartItems[0];
    }
  }

  @override
  void dispose() {
    _cityController.dispose();
    _recipientNameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  int get _effectiveShippingCost =>
      _sendPhysicalModule ? (_selectedShipping?.cost ?? 0) : 0;

  int get _effectiveTotalAmount =>
      _displayedCourse.price + _effectiveShippingCost;

  String get _effectiveTotalFormatted => _sendPhysicalModule &&
          _effectiveShippingCost > 0
      ? Course.formatRupiah(_effectiveTotalAmount)
      : _displayedCourse.priceFormatted;

  void _onMethodTapped(int index) {
    setState(() {
      if (_selectedMethodIndex == index) {
        _selectedMethodIndex = null; // Bisa toggle
      } else {
        _selectedMethodIndex = index;
      }
    });
  }

  /// Menampilkan Pop-up Validasi: "Harap Pilih Metode Pembayaran Terlebih Dahulu" (Frame 1)
  void _showSelectMethodDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 46),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
          decoration: BoxDecoration(
            color: const Color.fromRGBO(90, 88, 88, 0.92),
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Harap Pilih Metode\nPembayaran Terlebih Dahulu',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 78,
                height: 26,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cyanAppBar,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Oke',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMessageDialog(String message) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(
          message,
          style: const TextStyle(fontSize: 12.5, height: 1.4),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogCtx),
            style: ElevatedButton.styleFrom(
              backgroundColor: cyanAppBar,
              foregroundColor: Colors.black,
            ),
            child: const Text('Oke'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleCheckOngkir() async {
    final city = _cityController.text.trim();
    if (city.isEmpty) {
      _showMessageDialog('Harap masukkan nama kota tujuan pengiriman.');
      return;
    }

    setState(() => _isCheckingOngkir = true);
    try {
      final services = await StudentApiService.instance.checkOngkir(
        destinationCityName: city,
        courier: _selectedCourier,
      );
      if (!mounted) return;
      setState(() {
        _shippingOptions = services;
        _selectedShipping = services.isNotEmpty ? services.first : null;
      });
    } on ApiException catch (e) {
      if (mounted) _showMessageDialog(e.message);
    } catch (e) {
      if (mounted) _showMessageDialog('Gagal memeriksa ongkir: $e');
    } finally {
      if (mounted) setState(() => _isCheckingOngkir = false);
    }
  }

  /// Menangani klik tombol "Bayar dan mulai belajar"
  Future<void> _handlePayAndStartLearning() async {
    if (_isProcessingPayment) return;

    if (_selectedMethodIndex == null) {
      // Kondisi Frame 1: Munculkan Dialog Validasi
      _showSelectMethodDialog();
      return;
    }

    final Course baseCourse = widget.course ?? _displayedCourse.toCourse();
    final Course resolvedCourse =
        AppService.instance.resolveCourseWithApiId(baseCourse);
    final int? numericCourseId = resolvedCourse.numericCourseId;
    final bool hasToken = await AppService.instance.hasAuthenticatedSession;

    if (!hasToken || numericCourseId == null) {
      // Fallback sinkron untuk widget test / mode demo lokal
      AppService.instance.purchaseCourse(resolvedCourse);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const PaymentSuccessScreen(),
        ),
      );
      return;
    }

    Map<String, dynamic>? shipmentPayload;
    if (_sendPhysicalModule) {
      if (_selectedShipping == null) {
        _showMessageDialog(
          'Silakan cek ongkir dan pilih layanan kurir terlebih dahulu.',
        );
        return;
      }
      final recipientName = _recipientNameController.text.trim();
      final address = _addressController.text.trim();
      final city = _cityController.text.trim();
      if (recipientName.isEmpty || address.isEmpty || city.isEmpty) {
        _showMessageDialog(
          'Lengkapi nama penerima, kota, dan alamat pengiriman modul fisik.',
        );
        return;
      }
      shipmentPayload = {
        'recipient_name': recipientName,
        'address': address,
        'city_name': city,
        'courier': _selectedCourier,
        'service': _selectedShipping!.service,
        'shipping_cost': _selectedShipping!.cost,
      };
    }

    setState(() => _isProcessingPayment = true);
    try {
      final selectedMethod = _paymentMethods[_selectedMethodIndex!];
      int orderId;

      try {
        final order = await StudentApiService.instance.createOrder(
          courseIds: [numericCourseId],
          paymentMethod: selectedMethod.id,
        );
        orderId = order.id;
      } on ApiException catch (e) {
        final existingId = e.errors?['existing_order_id'];
        if (e.statusCode == 409 && existingId is int) {
          orderId = existingId;
        } else {
          rethrow;
        }
      }

      final snap = await StudentApiService.instance.createMidtransTransaction(
        orderId: orderId,
        sendPhysicalModule: _sendPhysicalModule,
        shipment: shipmentPayload,
      );

      if (!mounted) return;
      setState(() => _isProcessingPayment = false);

      if (snap.isSandboxMock) {
        final paid = await _showSandboxMockPaymentDialog(snap);
        if (paid && mounted) {
          await AppService.instance.refreshMyCoursesFromApi();
          await AppService.instance.refreshCartFromApi();
          AppService.instance.purchaseCourse(resolvedCourse);
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const PaymentSuccessScreen(),
            ),
          );
        }
      } else {
        if (snap.redirectUrl.isNotEmpty) {
          await LiveClassLauncher.launch(snap.redirectUrl);
        }
        if (!mounted) return;
        final paid = await _showMidtransWaitingDialog(snap);
        if (paid && mounted) {
          await AppService.instance.refreshMyCoursesFromApi();
          await AppService.instance.refreshCartFromApi();
          AppService.instance.purchaseCourse(resolvedCourse);
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const PaymentSuccessScreen(),
            ),
          );
        }
      }
    } on ApiException catch (e) {
      if (mounted) _showMessageDialog(e.message);
    } catch (e) {
      if (mounted) _showMessageDialog('Gagal memproses checkout: $e');
    } finally {
      if (mounted) setState(() => _isProcessingPayment = false);
    }
  }

  Future<bool> _showSandboxMockPaymentDialog(MidtransSnapResult snap) async {
    bool isConfirming = false;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (sbCtx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: const Text(
            'Pembayaran Midtrans (Mode Sandbox)',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kode Order: ${snap.order.orderCode}',
                  style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 4),
              Text('Snap Token: ${snap.snapToken}',
                  style: const TextStyle(fontSize: 11, color: Colors.black54)),
              const SizedBox(height: 8),
              Text(
                'Total: ${Course.formatRupiah(snap.order.totalAmount)}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: priceColor,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isConfirming
                  ? null
                  : () => Navigator.pop(dialogCtx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: isConfirming
                  ? null
                  : () async {
                      setDialogState(() => isConfirming = true);
                      try {
                        await StudentApiService.instance
                            .confirmSandboxMockSettlement(
                          orderCode: snap.order.orderCode,
                          grossAmount: snap.order.totalAmount,
                        );
                        if (dialogCtx.mounted) {
                          Navigator.pop(dialogCtx, true);
                        }
                      } catch (e) {
                        if (sbCtx.mounted) {
                          setDialogState(() => isConfirming = false);
                          ScaffoldMessenger.of(sbCtx).showSnackBar(
                            SnackBar(content: Text('Konfirmasi gagal: $e')),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: cyanAppBar,
                foregroundColor: Colors.black,
              ),
              child: isConfirming
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Konfirmasi Bayar Sekarang'),
            ),
          ],
        ),
      ),
    );
    return result == true;
  }

  Future<bool> _showMidtransWaitingDialog(MidtransSnapResult snap) async {
    bool isChecking = false;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (sbCtx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: const Text(
            'Selesaikan Pembayaran Midtrans',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Order: ${snap.order.orderCode}',
                  style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              const Text(
                'Selesaikan pembayaran pada halaman Midtrans Snap lalu tekan tombol cek status di bawah.',
                style: TextStyle(fontSize: 11.5, color: Colors.black87),
              ),
            ],
          ),
          actions: [
            if (snap.redirectUrl.isNotEmpty)
              TextButton(
                onPressed: () => LiveClassLauncher.launch(snap.redirectUrl),
                child: const Text('Buka Ulang Snap'),
              ),
            ElevatedButton(
              onPressed: isChecking
                  ? null
                  : () async {
                      setDialogState(() => isChecking = true);
                      try {
                        final latest = await StudentApiService.instance
                            .fetchOrderDetail(snap.order.id);
                        if (latest.status.toUpperCase() == 'PAID') {
                          if (dialogCtx.mounted) {
                            Navigator.pop(dialogCtx, true);
                          }
                          return;
                        }
                        if (sbCtx.mounted) {
                          setDialogState(() => isChecking = false);
                          ScaffoldMessenger.of(sbCtx).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Status pesanan saat ini: ${latest.status}',
                              ),
                            ),
                          );
                        }
                      } catch (e) {
                        if (sbCtx.mounted) {
                          setDialogState(() => isChecking = false);
                          ScaffoldMessenger.of(sbCtx).showSnackBar(
                            SnackBar(content: Text('Gagal cek status: $e')),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: cyanAppBar,
                foregroundColor: Colors.black,
              ),
              child: const Text('Cek Status Pembayaran'),
            ),
          ],
        ),
      ),
    );
    return result == true;
  }

  void _handleBottomNavTap(BuildContext context, int index) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => MainNavigationScreen(initialIndex: index),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: cyanAppBar,
        elevation: 0,
        toolbarHeight: 56,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Check out',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // Konten Scrollable Check out
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ==========================================
                  // 1. Kartu Ringkasan Kursus yang Dipesan
                  // ==========================================
                  _buildOrderedCourseCard(),
                  const SizedBox(height: 16),

                  // ==========================================
                  // 2. Seksi "Pilih Metode Pembayaran"
                  // ==========================================
                  const Text(
                    'Pilih Metode Pembayaran',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 5 Kartu Metode Pembayaran
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _paymentMethods.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final method = _paymentMethods[index];
                      final isSelected = _selectedMethodIndex == index;
                      return _buildPaymentMethodCard(method, index, isSelected);
                    },
                  ),
                  const SizedBox(height: 14),

                  // Opsi Tambahan: Pengiriman Modul Fisik & Cek Ongkir
                  _buildPhysicalModuleSection(),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // ==========================================
          // 3. Panel Bawah: Total Pembayaran & Tombol Bayar
          // ==========================================
          _buildBottomPaymentPanel(),

          // ==========================================
          // 4. Bottom Navigation Bar
          // ==========================================
          if (widget.showBottomNav) _buildBottomNavigationBar(context),
        ],
      ),
    );
  }

  Widget _buildOrderedCourseCard() {
    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black54, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            // Thumbnail Kursus Persegi Membulat 64x64
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CourseThumbnail(
                thumbnailUrl: _displayedCourse.thumbnailUrl,
                assetImage: _displayedCourse.assetImage,
                fallbackColor: _displayedCourse.fallbackColor,
                fallbackIcon: _displayedCourse.fallbackIcon,
                width: 64,
                height: 64,
                iconSize: 28,
              ),
            ),
            const SizedBox(width: 12),

            // Detail Kursus
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _displayedCourse.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    _displayedCourse.instructor,
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: Color(0xFF555555),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFC107),
                        size: 14,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        ' ${_displayedCourse.rating}',
                        style: const TextStyle(
                          fontSize: 9.5,
                          color: Color(0xFF444444),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _displayedCourse.priceFormatted,
                    style: const TextStyle(
                      color: priceColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodCard(
    PaymentMethodOption method,
    int index,
    bool isSelected,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 44,
      decoration: BoxDecoration(
        color: isSelected ? cyanSelectedCard : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? Colors.transparent : const Color(0xFFCCCCCC),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onMethodTapped(index),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                // Logo Pembayaran
                SizedBox(
                  width: 72,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: method.logo,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Nama Metode Pembayaran
                Expanded(
                  child: Text(
                    method.name,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF1E1E1E),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhysicalModuleSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFCCCCCC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_shipping_outlined, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Kirim Modul Cetak (+ Ongkir)',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                ),
              ),
              Switch(
                value: _sendPhysicalModule,
                activeTrackColor: cyanAppBar,
                activeThumbColor: Colors.black,
                onChanged: (val) {
                  setState(() {
                    _sendPhysicalModule = val;
                    if (!val) {
                      _selectedShipping = null;
                    }
                  });
                },
              ),
            ],
          ),
          if (_sendPhysicalModule) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _recipientNameController,
              style: const TextStyle(fontSize: 12),
              decoration: const InputDecoration(
                labelText: 'Nama Penerima',
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    style: const TextStyle(fontSize: 12),
                    decoration: const InputDecoration(
                      labelText: 'Kota Tujuan',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _selectedCourier,
                  items: const [
                    DropdownMenuItem(value: 'jne', child: Text('JNE')),
                    DropdownMenuItem(value: 'pos', child: Text('POS')),
                    DropdownMenuItem(value: 'tiki', child: Text('TIKI')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _selectedCourier = v);
                    }
                  },
                ),
                const SizedBox(width: 6),
                ElevatedButton(
                  onPressed: _isCheckingOngkir ? null : _handleCheckOngkir,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cyanAppBar,
                    foregroundColor: Colors.black,
                    elevation: 0,
                  ),
                  child: Text(
                    _isCheckingOngkir ? 'Cek...' : 'Cek Ongkir',
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _addressController,
              maxLines: 2,
              style: const TextStyle(fontSize: 12),
              decoration: const InputDecoration(
                labelText: 'Alamat Lengkap Pengiriman',
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
            if (_shippingOptions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _shippingOptions.map((opt) {
                  final selected = _selectedShipping?.service == opt.service;
                  return ChoiceChip(
                    label: Text(
                      '${opt.service} • ${opt.costFormatted} (${opt.etd})',
                      style: const TextStyle(fontSize: 10.5),
                    ),
                    selected: selected,
                    selectedColor: cyanAppBar,
                    onSelected: (_) {
                      setState(() => _selectedShipping = opt);
                    },
                  );
                }).toList(),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildBottomPaymentPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black26, width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Baris Total Pembayaran
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Text(
                _effectiveTotalFormatted,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: priceColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Tombol Merah Kapsul: "Bayar dan mulai belajar"
          Center(
            child: SizedBox(
              width: 155,
              height: 38,
              child: ElevatedButton(
                onPressed:
                    _isProcessingPayment ? null : _handlePayAndStartLearning,
                style: ElevatedButton.styleFrom(
                  backgroundColor: redPayButton,
                  foregroundColor: Colors.black,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: Colors.black87, width: 0.8),
                  ),
                ),
                child: _isProcessingPayment
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : const Text(
                        'Bayar dan mulai\nbelajar',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          height: 1.15,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: navBgColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(context, 0, Icons.home_filled, 'Beranda'),
            _buildNavItem(context, 1, Icons.search, 'Explore'),
            _buildNavItem(context, 2, Icons.menu_book_rounded, 'Kursus Saya'),
            _buildNavItem(context, 3, Icons.person, 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    int index,
    IconData icon,
    String label,
  ) {
    return Expanded(
      child: InkWell(
        onTap: () => _handleBottomNavTap(context, index),
        borderRadius: BorderRadius.circular(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24,
              color: const Color(0xFF222222),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFF222222),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
