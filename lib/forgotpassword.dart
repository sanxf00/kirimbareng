import 'package:flutter/material.dart';

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            const Text(
              "Jangan\nKhawatir!",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              "Masukkan alamat email Anda di bawah ini, dan kami akan "
                  "mengirimkan tautan untuk mengatur ulang kata sandi Anda. "
                  "Anda akan segera kembali ke jalur yang benar.",
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF5F5F5F),
                height: 1.4,
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Email Address",
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF5F5F5F),
              ),
            ),

            const SizedBox(height: 6),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Color(0xFFE1E1E1)),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.email_outlined, size: 22),
                  hintText: "kirimbareng.id@gmail.com",
                  hintStyle: TextStyle(
                    color: Color(0xFF9E9E9E),
                    fontSize: 15,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF49454F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),

                // 🔥 INI BAGIAN YANG KITA PERBAIKI
                onPressed: () {
                  Navigator.pushNamed(context, '/reset-password');
                },

                child: const Text(
                  "Lanjutkan",
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
