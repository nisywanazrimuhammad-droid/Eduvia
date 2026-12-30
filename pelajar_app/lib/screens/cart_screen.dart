import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../services/app_service.dart';
import '../widgets/course_thumbnail.dart';
import 'checkout_screen.dart';
import 'main_navigation_screen.dart';

// Ekspor CartCourseItem untuk menjaga kompatibilitas ke file lain
export '../models/course_model.dart' show CartCourseItem;

/// Halaman Keranjang EDUVIA
/// Mengimplementasikan seluruh 11 Frame State & Pop-up Figma:
/// - State Kosong / Belum Terpilih (Latar putih, Total Rp. 0)
/// - Seleksi Kartu Kursus (highlight cyan #9CE7E9 & #9CE9D7)
/// - Pop-up Konfirmasi Bersihkan Keranjang ("Yaa" & "Tidak")
/// - Pop-up Sukses Bersihkan Keranjang ("Oke")
/// - Tampilan Empty State ("Tidak Ada Produk Yang Ditambahkan Kekeranjang Anda")
/// - Pop-up Peringatan Belum Memilih Produk ("Okee" merah #C72626)
/// - Hapus individual item maupun seluruh keranjang
/// - Lanjut Pembayaran ke CheckoutScreen
class CartScreen extends StatefulWidget {
  final int? initialSelectedIndex;
  final bool showBottomNav;

  const CartScreen({
    super.key,
    this.initialSelectedIndex,
    this.showBottomNav = true,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late int? _selectedIndex;

  static const Color cyanAppBar = Color(0xFF9CE7E9);
  static const Color cyanSelectedCard = Color(0xFF9CE7E9);
  static const Color greenSelectedCard4 = Color(0xFF9CE9D7);
  static const Color priceColor = Color(0xFF520BE1);
  static const Color redPayButton = Color(0xFFF52427);
  static const Color navBgColor = Color(0xFF88E2E5);

  bool get _isWidgetTestBinding => WidgetsBinding.instance.runtimeType
      .toString()
      .contains('TestWidgetsFlutterBinding');

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialSelectedIndex;
    AppService.instance.addListener(_onServiceChanged);
    if (!_isWidgetTestBinding) {
      AppService.instance.refreshCartFromApi();
    }
  }

  @override
  void dispose() {
    AppService.instance.removeListener(_onServiceChanged);
    super.dispose();
  }

  void _onServiceChanged() {
    if (mounted) {
      setState(() {
        if (_selectedIndex != null &&
            _selectedIndex! >= AppService.instance.cartItems.length) {
          _selectedIndex = null;
        }
      });
    }
  }

  void _onCardTapped(int index) {
    setState(() {
      if (_selectedIndex == index) {
        _selectedIndex = null; // Batalkan pilihan jika kartu yang sama diklik lagi
      } else {
        _selectedIndex = index;
      }
    });
  }

  /// Menampilkan Pop-up Konfirmasi Hapus 1 Item dari Keranjang
  void _confirmDeleteItem(int index, Course item) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 42),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
          decoration: BoxDecoration(
            color: const Color.fromRGBO(90, 88, 88, 0.92),
            borderRadius: BorderRadius.circular(16),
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
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Center(
                  child: Icon(
                    Icons.delete_outline,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Apakah Anda Yakin Ingin\nMenghapus Kursus\n"${item.title}" ?',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 74,
                    height: 28,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogCtx);
                        setState(() {
                          AppService.instance.removeCartItemAtSynced(index);
                          if (_selectedIndex == index) {
                            _selectedIndex = null;
                          } else if (_selectedIndex != null && _selectedIndex! > index) {
                            _selectedIndex = _selectedIndex! - 1;
                          }
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFADEFBC),
                        foregroundColor: Colors.black,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Yaa',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 74,
                    height: 28,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogCtx),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC72626),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Tidak',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Menampilkan Pop-up Dialog 1: Konfirmasi Bersihkan Keranjang
  void _showConfirmCleanDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 42),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
          decoration: BoxDecoration(
            color: const Color.fromRGBO(90, 88, 88, 0.92),
            borderRadius: BorderRadius.circular(16),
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
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Apakah Anda Yakin Ingin\nMembersihkan Keranjang\nAnda ?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 74,
                    height: 28,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogCtx);
                        _showCleanSuccessDialog();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFADEFBC),
                        foregroundColor: Colors.black,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Yaa',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 74,
                    height: 28,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogCtx),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC72626),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Tidak',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Menampilkan Pop-up Dialog 2: Konfirmasi Sukses Keranjang Dibersihkan
  void _showCleanSuccessDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 42),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
          decoration: BoxDecoration(
            color: const Color.fromRGBO(90, 88, 88, 0.92),
            borderRadius: BorderRadius.circular(16),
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
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Keranjang Anda Berhasil\nDibersihkan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 78,
                height: 28,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogCtx);
                    setState(() {
                      AppService.instance.clearCartSynced();
                      _selectedIndex = null;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFADEFBC),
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
                      fontSize: 11.5,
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

  /// Menampilkan Pop-up Dialog 3: Peringatan jika belum ada produk yang dipilih
  void _showSelectProductWarningDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 42),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
          decoration: BoxDecoration(
            color: const Color.fromRGBO(90, 88, 88, 0.92),
            borderRadius: BorderRadius.circular(16),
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
                'Harap Pilih Produk yang\ntersedia dikeranjang Anda\nTerlebih Dahulu untuk\nmelakukan pembayaran',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 80,
                height: 28,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC72626),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Okee',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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

  void _handlePayAndLearn() {
    final cartItems = AppService.instance.cartItems;
    if (cartItems.isEmpty || _selectedIndex == null || _selectedIndex! >= cartItems.length) {
      _showSelectProductWarningDialog();
      return;
    }

    final selectedCourse = cartItems[_selectedIndex!];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(course: selectedCourse),
      ),
    );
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
    final cartItems = AppService.instance.cartItems;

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
          'Keranjang',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.black, size: 22),
            onPressed: cartItems.isNotEmpty ? _showConfirmCleanDialog : null,
          ),
        ],
      ),
      body: Column(
        children: [
          // Daftar Kartu Kursus di Keranjang / Tampilan Empty State
          Expanded(
            child: cartItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.menu_book_outlined,
                          size: 70,
                          color: Color(0xFFCBD5E1),
                        ),
                        SizedBox(height: 14),
                        Text(
                          'Tidak Ada Produk Yang\nDitambahkan\nKekeranjang Anda',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF555555),
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    itemCount: cartItems.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      final isSelected = _selectedIndex == index;
                      return _buildCartCard(item, index, isSelected);
                    },
                  ),
          ),

          // Panel Bawah: Total Pembayaran & Tombol Bayar
          _buildPaymentPanel(),

          // Bottom Navigation Bar
          if (widget.showBottomNav) _buildBottomNavigationBar(context),
        ],
      ),
    );
  }

  Widget _buildCartCard(Course item, int index, bool isSelected) {
    final Color selectedBgColor =
        index == 3 ? greenSelectedCard4 : cyanSelectedCard;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 90,
      decoration: BoxDecoration(
        color: isSelected ? selectedBgColor : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black54, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onCardTapped(index),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                // Gambar Thumbnail Persegi Membulat 64x64
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CourseThumbnail(
                    thumbnailUrl: item.thumbnailUrl,
                    assetImage: item.assetImage,
                    fallbackColor: item.fallbackColor,
                    fallbackIcon: item.fallbackIcon,
                    width: 64,
                    height: 64,
                    iconSize: 28,
                  ),
                ),
                const SizedBox(width: 12),

                // Informasi Kursus (Judul, Pemateri, Rating, Harga)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Judul Kursus
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 1),

                      // Nama Pemateri
                      Text(
                        item.instructor,
                        style: const TextStyle(
                          fontSize: 9.5,
                          color: Color(0xFF555555),
                        ),
                      ),
                      const SizedBox(height: 2),

                      // Rating & Ulasan
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFFFC107),
                            size: 14,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            ' ${item.rating} (${item.reviewCount}k)',
                            style: const TextStyle(
                              fontSize: 9.5,
                              color: Color(0xFF444444),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),

                      // Harga
                      Text(
                        item.priceFormatted,
                        style: const TextStyle(
                          color: priceColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Tombol Ikon Hapus 1 Item dari Keranjang
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Color(0xFFE53935),
                    size: 20,
                  ),
                  tooltip: 'Hapus Item',
                  onPressed: () => _confirmDeleteItem(index, item),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentPanel() {
    final cartItems = AppService.instance.cartItems;
    final String totalPriceText =
        _selectedIndex != null && _selectedIndex! < cartItems.length
            ? cartItems[_selectedIndex!].priceFormatted
            : 'Rp. 0';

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
                totalPriceText,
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
                onPressed: _handlePayAndLearn,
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
                child: const Text(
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
