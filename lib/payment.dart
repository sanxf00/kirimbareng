import 'package:flutter/material.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({Key? key}) : super(key: key);

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  bool _isPaymentExpanded = false;
  String? _selectedPaymentMethod;

  final List<PaymentMethodModel> _paymentMethods = [
    PaymentMethodModel(name: 'QRIS', image: 'qris'),
    PaymentMethodModel(name: 'Mastercard', image: 'mastercard'),
    PaymentMethodModel(name: 'Visa', image: 'visa'),
    PaymentMethodModel(name: 'BCA', image: 'bca'),
    PaymentMethodModel(name: 'BNI', image: 'bni'),
    PaymentMethodModel(name: 'Danamon', image: 'danamon'),
    PaymentMethodModel(name: 'BSI', image: 'bsi'),
    PaymentMethodModel(name: 'Permata', image: 'permata'),
    PaymentMethodModel(name: 'Indomaret', image: 'indomaret'),
    PaymentMethodModel(name: 'Mandiri', image: 'mandiri'),
    PaymentMethodModel(name: 'BRI', image: 'bri'),
    PaymentMethodModel(name: 'OVO', image: 'ovo'),
    PaymentMethodModel(name: 'ShopeePay', image: 'shopeepay'),
    PaymentMethodModel(name: 'LinkAja', image: 'linkaja'),
    PaymentMethodModel(name: 'Telkomsel', image: 'telkomsel'),
    PaymentMethodModel(name: 'Indomaret', image: 'indomaret2'),
    PaymentMethodModel(name: 'Alfamart', image: 'alfamart'),
  ];

  @override
  Widget build(BuildContext context) {
    // Terima arguments dari route
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final String? dari = args?['dari'];
    final String? ke = args?['ke'];
    final String? tanggal = args?['tanggal'];
    final int? jumlahBarang = args?['jumlahBarang'];
    final String? armada = args?['armada'];
    final String? asuransi = args?['asuransi'];
    final int? biayaPengiriman = args?['biayaPengiriman'];
    final int biayaPacking = args?['biayaPacking'] ?? 0; // Tambahkan biaya packing

    // Hitung total dengan biaya packing
    final int subtotal = (biayaPengiriman ?? 54000) + biayaPacking;
    final double ppn = subtotal * 0.11;
    final int totalAkhir = (subtotal + ppn).toInt();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0052A3), Color(0xFF003B73)],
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
              'Total Biaya',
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
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ringkasan Pesanan Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ringkasan Pesanan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF212121),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow('Dari', dari ?? 'Kemang 1/11'),
                        _buildDetailRow('Ke', ke ?? 'Pondok Indah'),
                        _buildDetailRow('Tanggal', tanggal ?? '27 November 2025, 10:00'),
                        _buildDetailRow('Jumlah Barang', '${jumlahBarang ?? 1} barang'),
                        _buildDetailRow('Armada', armada ?? 'JNT'),
                        _buildDetailRow('Asuransi', asuransi ?? 'Tanpa Asuransi'),
                        const Divider(height: 24, thickness: 1),
                        _buildDetailRow(
                          'Biaya Pengiriman',
                          'Rp ${_formatCurrency(biayaPengiriman ?? 54000)}',
                          isBold: false,
                        ),
                        // Tampilkan biaya packing jika ada
                        if (biayaPacking > 0)
                          _buildDetailRow(
                            'Biaya Packing',
                            'Rp ${_formatCurrency(biayaPacking)}',
                            isBold: false,
                          ),
                        _buildDetailRow(
                          'PPN 11%',
                          'Rp ${_formatCurrency(ppn.toInt())}',
                          isBold: false,
                        ),
                        const Divider(height: 24, thickness: 1),
                        _buildDetailRow(
                          'Total',
                          'Rp ${_formatCurrency(totalAkhir)}',
                          isBold: true,
                          isTotal: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Payment Method Section
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              _isPaymentExpanded = !_isPaymentExpanded;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.payment_rounded,
                                  color: Color(0xFF0052A3),
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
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
                                      if (_selectedPaymentMethod != null) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          _selectedPaymentMethod!,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Color(0xFF757575),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Icon(
                                  _isPaymentExpanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: const Color(0xFF757575),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_isPaymentExpanded) ...[
                          const Divider(height: 1),
                          Container(
                            padding: const EdgeInsets.all(16),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 1,
                              ),
                              itemCount: _paymentMethods.length,
                              itemBuilder: (context, index) {
                                final method = _paymentMethods[index];
                                final isSelected = _selectedPaymentMethod == method.name;

                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedPaymentMethod = method.name;
                                    });
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isSelected
                                            ? const Color(0xFF0052A3)
                                            : const Color(0xFFE0E0E0),
                                        width: isSelected ? 2 : 1,
                                      ),
                                      boxShadow: [
                                        if (isSelected)
                                          BoxShadow(
                                            color: const Color(0xFF0052A3).withOpacity(0.1),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF5F5F5),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Center(
                                            child: _getPaymentIcon(method.name),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          method.name,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                            color: isSelected
                                                ? const Color(0xFF0052A3)
                                                : const Color(0xFF757575),
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),

          // Bottom Buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _selectedPaymentMethod != null
                          ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Pembayaran dengan $_selectedPaymentMethod berhasil!',
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF424242),
                        disabledBackgroundColor: const Color(0xFFBDBDBD),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Bayar Sekarang',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () {
                              // Handle Revisi
                              Navigator.pop(context);
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFF4CAF50),
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Revisi',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF4CAF50),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () {
                              // Handle Batalkan
                              _showCancelDialog(context);
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFFEF5350),
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Batalkan',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFEF5350),
                              ),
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
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false, bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label :',
            style: TextStyle(
              fontSize: isTotal ? 15 : 13,
              fontWeight: isBold || isTotal ? FontWeight.w600 : FontWeight.w400,
              color: isTotal ? const Color(0xFF212121) : const Color(0xFF757575),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: isTotal ? 15 : 13,
                fontWeight: isBold || isTotal ? FontWeight.w600 : FontWeight.w400,
                color: const Color(0xFF212121),
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _getPaymentIcon(String name) {
    final iconMap = {
      'QRIS': Icons.qr_code_2,
      'Mastercard': Icons.credit_card,
      'Visa': Icons.credit_card,
      'BCA': Icons.account_balance,
      'BNI': Icons.account_balance,
      'Danamon': Icons.account_balance,
      'BSI': Icons.account_balance,
      'Permata': Icons.account_balance,
      'Indomaret': Icons.store,
      'Mandiri': Icons.account_balance,
      'BRI': Icons.account_balance,
      'OVO': Icons.account_balance_wallet,
      'ShopeePay': Icons.account_balance_wallet,
      'LinkAja': Icons.account_balance_wallet,
      'Alfamart': Icons.store,
    };

    return Icon(
      iconMap[name] ?? Icons.payment,
      color: const Color(0xFF0052A3),
      size: 24,
    );
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: const Text(
          'Batalkan Pesanan?',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Text(
          'Apakah Anda yakin ingin membatalkan pesanan ini?',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Tidak',
              style: TextStyle(
                color: Color(0xFF757575),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pesanan dibatalkan'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text(
              'Ya, Batalkan',
              style: TextStyle(
                color: Color(0xFFEF5350),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
    );
  }
}

class PaymentMethodModel {
  final String name;
  final String image;

  PaymentMethodModel({
    required this.name,
    required this.image,
  });
}