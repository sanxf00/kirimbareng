import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({Key? key}) : super(key: key);

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String? _selectedPaymentMethod;
  bool _isPaying = false;

  static const String baseApiUrl = 'http://10.0.2.2:3000';

  final Map<String, List<PaymentMethodModel>> _paymentCategories = {
    'E-Wallet': [
      PaymentMethodModel(name: 'OVO', icon: Icons.account_balance_wallet, color: Color(0xFF4C3494)),
      PaymentMethodModel(name: 'GoPay', icon: Icons.account_balance_wallet, color: Color(0xFF00AA13)),
      PaymentMethodModel(name: 'DANA', icon: Icons.account_balance_wallet, color: Color(0xFF118EEA)),
      PaymentMethodModel(name: 'ShopeePay', icon: Icons.account_balance_wallet, color: Color(0xFFEE4D2D)),
      PaymentMethodModel(name: 'LinkAja', icon: Icons.account_balance_wallet, color: Color(0xFFE41E13)),
    ],
    'Transfer Bank': [
      PaymentMethodModel(name: 'BCA', icon: Icons.account_balance, color: Color(0xFF0066AE)),
      PaymentMethodModel(name: 'BNI', icon: Icons.account_balance, color: Color(0xFFEF7D00)),
      PaymentMethodModel(name: 'Mandiri', icon: Icons.account_balance, color: Color(0xFF004B8D)),
      PaymentMethodModel(name: 'BRI', icon: Icons.account_balance, color: Color(0xFF003D7A)),
      PaymentMethodModel(name: 'Permata', icon: Icons.account_balance, color: Color(0xFF00AA5B)),
    ],
    'Kartu Kredit/Debit': [
      PaymentMethodModel(name: 'Visa', icon: Icons.credit_card, color: Color(0xFF1A1F71)),
      PaymentMethodModel(name: 'Mastercard', icon: Icons.credit_card, color: Color(0xFFEB001B)),
      PaymentMethodModel(name: 'JCB', icon: Icons.credit_card, color: Color(0xFF0066B2)),
    ],
    'Lainnya': [
      PaymentMethodModel(name: 'QRIS', icon: Icons.qr_code_scanner, color: Color(0xFF00AA5B)),
      PaymentMethodModel(name: 'Indomaret', icon: Icons.store, color: Color(0xFFFFDD00)),
      PaymentMethodModel(name: 'Alfamart', icon: Icons.store, color: Color(0xFFED1C24)),
    ],
  };

  String _formatCurrency(num amount) {
    final int a = amount.round();
    return a.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
    );
  }

  void _snack(String msg, {Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color ?? Colors.black87),
    );
  }

  Future<Map<String, dynamic>?> _createSnapTransaction({
    required String orderId,
    required int grossAmount,
    required String selectedMethod,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseApiUrl/api/midtrans/snap'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'order_id': orderId,
          'gross_amount': grossAmount,
          'selected_method': selectedMethod,
          'customer': {
            'first_name': 'Antonio',
            'email': 'antonio@example.com',
            'phone': '08123456789',
          },
          'items': items,
        }),
      );

      if (res.statusCode != 200) return null;
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _checkPaymentStatus(String orderId) async {
    try {
      final res = await http.get(Uri.parse('$baseApiUrl/api/midtrans/status/$orderId'));
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return data['transaction_status']?.toString();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final String dari = (args?['dari'] as String?) ?? 'Kemang 1/11';
    final String ke = (args?['ke'] as String?) ?? 'Pondok Indah';
    final String tanggal = (args?['tanggal'] as String?) ?? '27 Nov 2025, 10:00';
    final int jumlahBarang = (args?['jumlahBarang'] as int?) ?? 1;
    final String armada = (args?['armada'] as String?) ?? 'JNT';
    final String asuransi = (args?['asuransi'] as String?) ?? 'Tanpa Asuransi';
    final int biayaPengiriman = (args?['biayaPengiriman'] as int?) ?? 54000;
    final int biayaPacking = (args?['biayaPacking'] as int?) ?? 0;

    final String orderId = (args?['orderId'] as String?) ?? 'ORDER-${DateTime.now().millisecondsSinceEpoch}';

    final int subtotal = biayaPengiriman + biayaPacking;
    final double ppn = subtotal * 0.11;
    final int totalAkhir = (subtotal + ppn).round();

    final items = <Map<String, dynamic>>[
      {'id': 'SHIP', 'price': biayaPengiriman, 'quantity': 1, 'name': 'Biaya Pengiriman ($armada)'},
      if (biayaPacking > 0) {'id': 'PACK', 'price': biayaPacking, 'quantity': 1, 'name': 'Biaya Packing'},
      {'id': 'TAX', 'price': ppn.round(), 'quantity': 1, 'name': 'PPN 11%'},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF263A79), Color(0xFF1A2A5E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Checkout',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Alamat Section
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.location_on, color: Color(0xFF263A79), size: 20),
                            const SizedBox(width: 8),
                            const Text(
                              'Alamat Pengiriman',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF212121),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF263A79),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'DARI',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          dari,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Color(0xFF212121),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFC107),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'KE',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          ke,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Color(0xFF212121),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    tanggal,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF757575),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => _snack("Ubah alamat", color: Colors.orange),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(50, 30),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Ubah',
                                style: TextStyle(
                                  color: Color(0xFF263A79),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Detail Pesanan
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detail Pesanan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF212121),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _detailRow(Icons.inventory_2_outlined, 'Jumlah Barang', '$jumlahBarang Item'),
                        _detailRow(Icons.local_shipping_outlined, 'Armada', armada),
                        _detailRow(Icons.shield_outlined, 'Asuransi', asuransi),
                        if (biayaPacking > 0)
                          _detailRow(Icons.inventory_outlined, 'Packing', 'Ya'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Metode Pembayaran
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Metode Pembayaran',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF212121),
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (var category in _paymentCategories.entries) ...[
                          Text(
                            category.key,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF757575),
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...category.value.map((method) => _paymentMethodTile(method)),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Rincian Pembayaran
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rincian Pembayaran',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF212121),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _priceRow('Biaya Pengiriman', biayaPengiriman),
                        if (biayaPacking > 0) _priceRow('Biaya Packing', biayaPacking),
                        _priceRow('PPN 11%', ppn.round()),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Pembayaran',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF212121),
                              ),
                            ),
                            Text(
                              'Rp ${_formatCurrency(totalAkhir)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF263A79),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),

          // Bottom Payment Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Total Pembayaran',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF757575),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Rp ${_formatCurrency(totalAkhir)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF263A79),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: (_selectedPaymentMethod != null && !_isPaying)
                            ? () async {
                          setState(() => _isPaying = true);
                          try {
                            final snap = await _createSnapTransaction(
                              orderId: orderId,
                              grossAmount: totalAkhir,
                              selectedMethod: _selectedPaymentMethod!,
                              items: items,
                            );

                            if (!mounted) return;

                            if (snap == null) {
                              _snack("Gagal membuat transaksi", color: Colors.red);
                              return;
                            }

                            final redirectUrl = snap['redirect_url'] as String?;
                            if (redirectUrl == null) {
                              _snack("Redirect URL kosong", color: Colors.red);
                              return;
                            }

                            final uri = Uri.parse(redirectUrl);
                            final ok = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);

                            if (!ok && mounted) {
                              _snack("Tidak bisa membuka pembayaran", color: Colors.red);
                            } else if (mounted) {
                              final status = await _checkPaymentStatus(orderId);
                              if (!mounted) return;
                              _snack("Status: ${status ?? "unknown"}");
                            }
                          } finally {
                            if (mounted) setState(() => _isPaying = false);
                          }
                        }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF263A79),
                          disabledBackgroundColor: const Color(0xFFBDBDBD),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: _isPaying
                            ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : const Text(
                          'Bayar',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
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

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF757575)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF757575),
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF212121),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, int amount) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF757575),
            ),
          ),
          Text(
            'Rp ${_formatCurrency(amount)}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF212121),
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentMethodTile(PaymentMethodModel method) {
    final isSelected = _selectedPaymentMethod == method.name;

    return GestureDetector(
      onTap: () => setState(() => _selectedPaymentMethod = method.name),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF263A79).withOpacity(0.05) : Colors.white,
          border: Border.all(
            color: isSelected ? const Color(0xFF263A79) : const Color(0xFFE0E0E0),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: method.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                method.icon,
                color: method.color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                method.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: const Color(0xFF212121),
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF263A79),
                size: 20,
              )
            else
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFBDBDBD), width: 2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PaymentMethodModel {
  final String name;
  final IconData icon;
  final Color color;

  PaymentMethodModel({
    required this.name,
    required this.icon,
    required this.color,
  });
}