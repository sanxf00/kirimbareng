import 'package:flutter/material.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  bool obscure1 = true;
  bool obscure2 = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),

      body: SingleChildScrollView(   // 🔥 FIX BERANTAKAN
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 10),

              Center(
                child: Image.asset(
                  "assets/reset.png",
                  width: 180,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "Masukkan kata sandi baru Anda di bawah ini dan amankan akun Anda. "
                    "Anda sedang menuju login yang lebih kuat dan aman!",
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF5F5F5F),
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 30),

              // ================= PASSWORD BARU =================
              const Text(
                "Password Baru",
                style: TextStyle(
                  fontSize: 15,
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
                child: TextField(
                  obscureText: obscure1,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    prefixIcon: const Icon(Icons.lock_outline),
                    hintText: "********",
                    hintStyle: const TextStyle(
                      color: Color(0xFF9E9E9E),
                      fontSize: 16,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscure1 ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() => obscure1 = !obscure1);
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ================= KONFIRM PASSWORD BARU =================
              const Text(
                "Konfirmasi Password Baru",
                style: TextStyle(
                  fontSize: 15,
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
                child: TextField(
                  obscureText: obscure2,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    prefixIcon: const Icon(Icons.lock_outline),
                    hintText: "********",
                    hintStyle: const TextStyle(
                      color: Color(0xFF9E9E9E),
                      fontSize: 16,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscure2 ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() => obscure2 = !obscure2);
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF49454F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pushNamed(context, '/login');
                  },
                  child: const Text(
                    "Masuk",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
