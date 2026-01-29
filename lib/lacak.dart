import 'package:flutter/material.dart';
import '../widgets/custom_bottom_navbar.dart';

class LacakPage extends StatefulWidget {
  const LacakPage({super.key});

  @override
  State<LacakPage> createState() => _LacakPageState();
}

class _LacakPageState extends State<LacakPage> {
  String _selectedFilter = 'Semua';
  String _prevFilter = 'Semua';

  final Color primaryBlue = const Color(0xFF263A79);

  final List<String> _filters = const [
    'Semua',
    'Menunggu',
    'Dipickup',
    'Dalam Perjalanan',
    'Terkirim',
  ];

  final List<Map<String, dynamic>> _dummyTracks = [
    {
      'orderId': 'ORDER-170000001',
      'title': '1 Asal - 1 Tujuan',
      'from': 'Kemang 1/11',
      'to': 'Pondok Indah',
      'date': '27 Nov 2025 • 10:00',
      'status': 'Dalam Perjalanan',
      'lastUpdate': 'Driver menuju drop point',
    },
    {
      'orderId': 'ORDER-170000002',
      'title': 'Multi Pickup - 1 Tujuan',
      'from': 'Gudang A, Gudang B',
      'to': 'Toko X',
      'date': '28 Nov 2025 • 09:30',
      'status': 'Dipickup',
      'lastUpdate': 'Pickup 1/2 selesai',
    },
    {
      'orderId': 'ORDER-170000003',
      'title': '1 Asal - Multi Drop',
      'from': 'Cilandak',
      'to': 'Toko A, Toko B',
      'date': '29 Nov 2025 • 14:00',
      'status': 'Menunggu',
      'lastUpdate': 'Menunggu armada tersedia',
    },
    {
      'orderId': 'ORDER-170000004',
      'title': '1 Asal - 1 Tujuan',
      'from': 'Tebet',
      'to': 'Kuningan',
      'date': '25 Nov 2025 • 18:00',
      'status': 'Terkirim',
      'lastUpdate': 'Pesanan selesai',
    },
  ];

  List<Map<String, dynamic>> get _filteredData {
    return _dummyTracks.where((t) {
      return _selectedFilter == 'Semua' || t['status'] == _selectedFilter;
    }).toList();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Menunggu':
        return const Color(0xFFFB8C00);
      case 'Dipickup':
        return primaryBlue;
      case 'Dalam Perjalanan':
        return const Color(0xFF5E35B1);
      case 'Terkirim':
        return const Color(0xFF2E7D32);
      default:
        return const Color(0xFF616161);
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Menunggu':
        return Icons.hourglass_top_rounded;
      case 'Dipickup':
        return Icons.storefront_rounded;
      case 'Dalam Perjalanan':
        return Icons.local_shipping_rounded;
      case 'Terkirim':
        return Icons.check_circle_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final data = _filteredData;

    final currentIndex = _filters.indexOf(_selectedFilter);
    final prevIndex = _filters.indexOf(_prevFilter);
    final slideFromRight = currentIndex > prevIndex;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),

      /// ❌ TIDAK ADA APPBAR
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 18),
              color: primaryBlue,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Cek Status Pengiriman",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Pilih filter untuk melihat pesanan",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            /// FILTER (KOTAK + ANIMASI GESER)
            Transform.translate(
              offset: Offset(0, -h * 0.02),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final segmentWidth =
                          constraints.maxWidth / _filters.length;
                      final selectedIndex =
                      _filters.indexOf(_selectedFilter);

                      return Stack(
                        children: [
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeInOut,
                            left: segmentWidth * selectedIndex,
                            top: 0,
                            bottom: 0,
                            width: segmentWidth,
                            child: Container(color: primaryBlue),
                          ),
                          Row(
                            children: _filters.map((f) {
                              final selected = f == _selectedFilter;
                              return Expanded(
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      _prevFilter = _selectedFilter;
                                      _selectedFilter = f;
                                    });
                                  },
                                  child: Center(
                                    child: Text(
                                      f,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: selected
                                            ? Colors.white
                                            : const Color(0xFF616161),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),

            /// ORDER LIST (CARD KOTAK + ANIMASI GESER)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                transitionBuilder: (child, animation) {
                  final offset = slideFromRight
                      ? const Offset(1, 0)
                      : const Offset(-1, 0);
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: offset,
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  );
                },
                child: Column(
                  key: ValueKey(_selectedFilter),
                  children: data.map((t) {
                    final status = t['status'];
                    final statusColor = _statusColor(status);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  t['orderId'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.12),
                                  border: Border.all(
                                      color:
                                      statusColor.withOpacity(0.4)),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      _statusIcon(status),
                                      size: 14,
                                      color: statusColor,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      status,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: statusColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            t['title'],
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text("${t['from']} → ${t['to']}"),
                          const SizedBox(height: 6),
                          Text(
                            t['date'],
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF757575),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            t['lastUpdate'],
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 90),
          ],
        ),
      ),

      bottomNavigationBar:
      const CustomBottomNavBar(currentIndex: 2),
    );
  }
}
