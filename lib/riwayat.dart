import 'package:flutter/material.dart';
import '../widgets/custom_bottom_navbar.dart';

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  String _formatCurrency(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    // ================== DUMMY DATA ==================
    // Anggap semua data di sini sudah SELESAI
    final List<RiwayatItem> riwayat = [
      RiwayatItem(
        tanggalLabel: '07 Jan 2026, 10:10',
        dari: 'Kemang 1/11',
        ke: 'Pondok Indah',
        total: 126000,
      ),
      RiwayatItem(
        tanggalLabel: '04 Jan 2026, 16:00',
        dari: 'Cawang',
        ke: 'Tebet',
        total: 98000,
      ),
      RiwayatItem(
        tanggalLabel: '02 Jan 2026, 09:30',
        dari: 'Pasar Minggu',
        ke: 'Setiabudi',
        total: 175000,
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),

      // ✅ APPBAR SAMA KAYAK ORDER.DART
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
              "Riwayat",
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

      body: riwayat.isEmpty
          ? const Center(
        child: Text(
          "Belum ada riwayat pengiriman",
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF757575),
            fontWeight: FontWeight.w600,
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: riwayat.length,
        itemBuilder: (context, index) {
          final item = riwayat[index];

          return GestureDetector(
            onTap: () {
              // NANTI BISA KE DETAIL RIWAYAT
              // Navigator.pushNamed(context, '/detail-riwayat');
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE0E0E0)),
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
                  // TANGGAL
                  Text(
                    item.tanggalLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF757575),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // RUTE
                  Text(
                    "${item.dari} → ${item.ke}",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF212121),
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 10),
                  const Divider(height: 1),
                  const SizedBox(height: 10),

                  // TOTAL
                  Row(
                    children: [
                      const Text(
                        "Total",
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF757575),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        "Rp ${_formatCurrency(item.total)}",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF003B73),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),

      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 3),
    );
  }
}

class RiwayatItem {
  final String tanggalLabel;
  final String dari;
  final String ke;
  final int total;

  RiwayatItem({
    required this.tanggalLabel,
    required this.dari,
    required this.ke,
    required this.total,
  });
}
