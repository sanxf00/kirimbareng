import 'package:flutter/material.dart';

class AsuransiPage extends StatefulWidget {
  const AsuransiPage({Key? key}) : super(key: key);

  @override
  State<AsuransiPage> createState() => _AsuransiPageState();
}

class _AsuransiPageState extends State<AsuransiPage> {
  int? selectedOption;

  @override
  Widget build(BuildContext context) {
    // Terima arguments dari route
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final String? armadaNama = args?['armadaNama'];
    final int? armadaHarga = args?['armadaHarga'];

    return Scaffold(
      backgroundColor: Colors.grey[50],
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
              'Pilih Asuransi',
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
                children: [
                  // Info Armada yang dipilih (opsional)
                  if (armadaNama != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF0052A3).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0052A3).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.local_shipping,
                              color: Color(0xFF0052A3),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Armada Terpilih',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF757575),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  armadaNama,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF212121),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (armadaHarga != null)
                            Text(
                              'Rp. ${_formatCurrency(armadaHarga)}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0052A3),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  _buildInsuranceOption(
                    index: 0,
                    icon: Icons.shield_outlined,
                    title: 'Tanpa Asuransi',
                    subtitle: 'Hemat biaya pengiriman',
                    price: null,
                    iconColor: Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  _buildInsuranceOption(
                    index: 1,
                    icon: Icons.shield_outlined,
                    title: 'Proteksi Barang',
                    subtitle: 'Ganti rugi jika barang rusak ringan atau hilang',
                    price: 'Rp. 5.000',
                    iconColor: Colors.green,
                  ),
                  const SizedBox(height: 12),
                  _buildInsuranceOption(
                    index: 2,
                    icon: Icons.shield_outlined,
                    title: 'Proteksi Kerusakan Total',
                    subtitle: 'Ganti rugi penuh jika barang rusak total',
                    price: 'Rp. 15.000',
                    iconColor: Colors.green,
                  ),
                  const SizedBox(height: 20),
                  _buildWarningCard(),
                ],
              ),
            ),
          ),
          _buildBottomButton(armadaNama, armadaHarga),
        ],
      ),
    );
  }

  Widget _buildInsuranceOption({
    required int index,
    required IconData icon,
    required String title,
    required String subtitle,
    String? price,
    required Color iconColor,
  }) {
    final isSelected = selectedOption == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedOption = index;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF0052A3) : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                        height: 1.3,
                      ),
                    ),
                    if (price != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        price,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWarningCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.orange[200]!,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange[700],
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Catatan Penting',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.orange[900],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Asuransi memberikan perlindungan ekstra untuk barang Anda selama pengiriman. Klaim dapat diajukan jika terjadi kerusakan atau kehilangan.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                      height: 1.4,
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

  Widget _buildBottomButton(String? armadaNama, int? armadaHarga) {
    return Container(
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
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: selectedOption != null
                ? () {
              // Hitung total biaya
              int biayaAsuransi = 0;
              String namaAsuransi = '';

              if (selectedOption == 0) {
                biayaAsuransi = 0;
                namaAsuransi = 'Tanpa Asuransi';
              } else if (selectedOption == 1) {
                biayaAsuransi = 5000;
                namaAsuransi = 'Proteksi Barang';
              } else if (selectedOption == 2) {
                biayaAsuransi = 15000;
                namaAsuransi = 'Proteksi Kerusakan Total';
              }

              final totalBiaya = (armadaHarga ?? 54000) + biayaAsuransi;

              // Navigasi ke halaman payment
              Navigator.pushNamed(
                context,
                '/payment',
                arguments: {
                  'dari': 'Kemang 1/11',
                  'ke': 'Pondok Indah',
                  'tanggal': '27 November 2025, 10:00',
                  'jumlahBarang': 1,
                  'armada': armadaNama ?? 'JNT',
                  'asuransi': namaAsuransi,
                  'biayaPengiriman': totalBiaya,
                },
              );
            }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF424242),
              disabledBackgroundColor: Colors.grey[400],
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Selanjutnya',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _getSelectedInsuranceName() {
    switch (selectedOption) {
      case 0:
        return 'Tanpa Asuransi';
      case 1:
        return 'Proteksi Barang';
      case 2:
        return 'Proteksi Kerusakan Total';
      default:
        return '';
    }
  }

  String _formatCurrency(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
    );
  }
}