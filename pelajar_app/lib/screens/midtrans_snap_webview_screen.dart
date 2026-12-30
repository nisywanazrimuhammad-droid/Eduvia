import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../services/live_class_launcher.dart';
import '../services/student_api_service.dart';

/// Halaman Pembayaran Midtrans Snap di dalam aplikasi (`pelajar_app`)
/// yang mendukung QRIS, Virtual Account, dan E-Wallet (GoPay/ShopeePay/DANA)
/// serta memantau status penyelesaian pesanan secara otomatis.
class MidtransSnapWebViewScreen extends StatefulWidget {
  final MidtransSnapResult snap;

  const MidtransSnapWebViewScreen({
    super.key,
    required this.snap,
  });

  @override
  State<MidtransSnapWebViewScreen> createState() =>
      _MidtransSnapWebViewScreenState();
}

class _MidtransSnapWebViewScreenState extends State<MidtransSnapWebViewScreen> {
  static const Color cyanAppBar = Color(0xFF9CE7E9);
  static const Color redPayButton = Color(0xFFF52427);

  WebViewController? _controller;
  bool _isPageLoading = true;
  bool _isCheckingStatus = false;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  void _initWebView() {
    final redirectUrl = widget.snap.redirectUrl.trim();
    if (redirectUrl.isEmpty || WebViewPlatform.instance == null) {
      _isPageLoading = false;
      return;
    }

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            if (mounted) {
              setState(() => _isPageLoading = true);
            }
            _inspectCallbackUrl(url);
          },
          onPageFinished: (_) {
            if (mounted) {
              setState(() => _isPageLoading = false);
            }
          },
          onNavigationRequest: (request) {
            final url = request.url;
            if (!url.startsWith('http://') && !url.startsWith('https://')) {
              LiveClassLauncher.launch(url);
              return NavigationDecision.prevent;
            }
            _inspectCallbackUrl(url);
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(redirectUrl));
  }

  void _inspectCallbackUrl(String url) {
    final lower = url.toLowerCase();
    if (lower.contains('transaction_status=settlement') ||
        lower.contains('transaction_status=capture') ||
        lower.contains('status_code=200')) {
      _checkOrderStatus(autoFromRedirect: true);
    }
  }

  Future<void> _checkOrderStatus({bool autoFromRedirect = false}) async {
    if (_isCheckingStatus) return;
    setState(() => _isCheckingStatus = true);
    try {
      final latest = await StudentApiService.instance
          .fetchOrderDetail(widget.snap.order.id);
      if (!mounted) return;
      if (latest.status.toUpperCase() == 'PAID') {
        Navigator.pop(context, true);
        return;
      }
      if (!autoFromRedirect) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Status pesanan saat ini: ${latest.status}. Selesaikan pembayaran di halaman Midtrans terlebih dahulu.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted || autoFromRedirect) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memeriksa status pembayaran: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isCheckingStatus = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: cyanAppBar,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context, false),
        ),
        title: const Text(
          'Pembayaran Midtrans',
          style: TextStyle(
            color: Colors.black,
            fontSize: 15.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (widget.snap.redirectUrl.isNotEmpty)
            IconButton(
              tooltip: 'Buka di Browser',
              icon: const Icon(Icons.open_in_new_rounded, color: Colors.black),
              onPressed: () => LiveClassLauncher.launch(widget.snap.redirectUrl),
            ),
        ],
      ),
      body: Column(
        children: [
          if (_isPageLoading)
            const LinearProgressIndicator(
              minHeight: 2.5,
              color: Color(0xFF520BE1),
              backgroundColor: Color(0xFFE0F7FA),
            ),
          Expanded(
            child: _controller != null
                ? WebViewWidget(controller: _controller!)
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.payment_rounded,
                            size: 48,
                            color: Color(0xFF00796B),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Order ${widget.snap.order.orderCode}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Halaman pembayaran Midtrans Snap (QRIS, Virtual Account, E-Wallet) siap dibuka.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12.5, color: Colors.black54),
                          ),
                          const SizedBox(height: 14),
                          if (widget.snap.redirectUrl.isNotEmpty)
                            ElevatedButton.icon(
                              onPressed: () => LiveClassLauncher.launch(
                                widget.snap.redirectUrl,
                              ),
                              icon: const Icon(Icons.open_in_new_rounded),
                              label: const Text('Buka Halaman Midtrans'),
                            ),
                        ],
                      ),
                    ),
                  ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.snap.order.orderCode,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'QRIS • VA Bank • E-Wallet',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed:
                        _isCheckingStatus ? null : () => _checkOrderStatus(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: redPayButton,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: _isCheckingStatus
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Cek Status Bayar',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
