import 'package:flutter/material.dart';
import 'register.dart';
import 'dashboard.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  bool obscure = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 80),

              // ================= LOGO =================
              Column(
                children: [
                  Image.asset(
                    "assets/logo.png",
                    width: 150,
                  ),
                  const SizedBox(height: 8),
                ],
              ),

              const SizedBox(height: 50),

              // ================= LABEL EMAIL =================
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Email",
                  style: TextStyle(
                    color: Color(0xFF5F5F5F),
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 6),

              // ================= TEXTFIELD EMAIL =================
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
                    hintText: "Masukkan email",
                    hintStyle: TextStyle(
                      color: Color(0xFF9E9E9E),
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // ================= PASSWORD =================
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Password",
                  style: TextStyle(
                    color: Color(0xFF5F5F5F),
                    fontSize: 16,
                  ),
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
                  obscureText: obscure,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    prefixIcon: const Icon(Icons.lock_outline),
                    hintText: "Masukkan Password",
                    hintStyle: const TextStyle(
                      color: Color(0xFF9E9E9E),
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscure ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() => obscure = !obscure);
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // ================= LUPA PASSWORD =================
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/forgot');
                  },
                  child: const Text(
                    "Lupa Password ?",
                    style: TextStyle(
                      color: Color(0xFF49454F),
                      fontSize: 12,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // ================= TOMBOL MASUK =================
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const DashboardPage()),
                    );
                  },
                  child: const Text(
                    "Masuk",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // ================= PEMBATAS ATAU =================
              Row(
                children: const [
                  Expanded(child: Divider(color: Color(0xFFE1E1E1))),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      "Atau",
                      style: TextStyle(
                        color: Color(0xFF5F5F5F),
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: Color(0xFFE1E1E1))),
                ],
              ),

              const SizedBox(height: 25),

              // ================= GOOGLE BUTTON =================
              Container(
                height: 52,
                decoration: BoxDecoration(
                  border: Border.all(color: Color(0xFF5F5F5F)),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      "assets/google.png",
                      width: 22,
                      height: 22,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Continue with Google",
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF212529),
                      ),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // ================= FOOTER DAFTAR =================
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Belum punya akun ?",
                    style: TextStyle(
                      color: Color(0xFF5F5F5F),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 6),

                  /// === NAVIGASI KE REGISTERPAGE ===
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterPage(),
                        ),
                      );
                    },
                    child: const Text(
                      "Daftar",
                      style: TextStyle(
                        color: Color(0xFF49454F),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
