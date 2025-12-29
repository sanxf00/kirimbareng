import 'package:flutter/material.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
  });

  // Fungsi navigasi yang langsung handle perpindahan halaman
  void _onItemTapped(BuildContext context, int index) {
    // Jika sudah di halaman yang sama, tidak perlu navigasi
    if (index == currentIndex) return;

    // Navigasi berdasarkan index
    switch (index) {
      case 0:
      // Beranda
        Navigator.pushReplacementNamed(context, '/');
        break;
      case 1:
      // Pesan (Order)
        Navigator.pushReplacementNamed(context, '/order');
        break;
      case 2:
      // Lacak
      // Navigator.pushReplacementNamed(context, '/lacak');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Halaman Lacak belum tersedia')),
        );
        break;
      case 3:
      // Riwayat
      // Navigator.pushReplacementNamed(context, '/riwayat');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Halaman Riwayat belum tersedia')),
        );
        break;
      case 4:
      // Profile
      // Navigator.pushReplacementNamed(context, '/profile');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Halaman Profile belum tersedia')),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                context: context,
                index: 0,
                icon: Icons.grid_view,
                label: "Beranda",
              ),
              _buildNavItem(
                context: context,
                index: 1,
                icon: Icons.receipt_long,
                label: "Pesan",
              ),
              _buildNavItem(
                context: context,
                index: 2,
                icon: Icons.my_location,
                label: "Lacak",
              ),
              _buildNavItem(
                context: context,
                index: 3,
                icon: Icons.access_time,
                label: "Riwayat",
              ),
              _buildNavItem(
                context: context,
                index: 4,
                icon: Icons.person_outline,
                label: "Profile",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = currentIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => _onItemTapped(context, index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 26,
                color: isSelected
                    ? const Color(0xFF003B73)
                    : Colors.black38,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: isSelected
                      ? const Color(0xFF003B73)
                      : Colors.black38,
                  fontWeight: isSelected
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}