import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dio/dio.dart';

import 'login.dart';
import '../services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  bool _loading = false;
  bool _agreeTerms = true;

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // 🔥 error dari backend
  String? _firstNameError;
  String? _lastNameError;
  String? _emailError;
  String? _phoneError;
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // ================= REGISTER =================
  Future<void> _handleRegister() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _firstNameError = null;
      _lastNameError = null;
      _emailError = null;
      _phoneError = null;
      _passwordError = null;
      _confirmError = null;
    });

    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final auth = AuthService();

      final res = await auth.register(
        name:
        '${firstNameController.text.trim()} ${lastNameController.text.trim()}',
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        password: passwordController.text,
        passwordConfirmation: confirmPasswordController.text,
        agreeTerms: _agreeTerms,
      );

      if (res['success'] == true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Login()),
        );
      } else {
        _handleBackendError(res);
      }
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map) {
        _handleBackendError(data);
      } else {
        _showMessage('Register gagal');
      }
    } finally {
      setState(() => _loading = false);
    }
  }

  void _handleBackendError(Map res) {
    final field = res['field'];
    final message = res['message'] ?? 'Register gagal';

    setState(() {
      switch (field) {
        case 'name':
          _firstNameError = message;
          break;
        case 'email':
          _emailError = message;
          break;
        case 'phone':
          _phoneError = message;
          break;
        case 'password':
          _passwordError = message;
          break;
        case 'password_confirmation':
          _confirmError = message;
          break;
        default:
          _showMessage(message);
      }
    });
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              const SizedBox(height: 50),
              Image.asset("assets/logo.png", width: 120),
              const SizedBox(height: 40),

              Row(
                children: [
                  Expanded(
                    child: _field(
                      controller: firstNameController,
                      label: "Nama Depan",
                      error: _firstNameError,
                      validator: (v) =>
                      v == null || v.isEmpty ? "Wajib diisi" : null,
                      onChanged: () =>
                          setState(() => _firstNameError = null),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(
                      controller: lastNameController,
                      label: "Nama Belakang",
                      error: _lastNameError,
                      validator: (v) =>
                      v == null || v.isEmpty ? "Wajib diisi" : null,
                      onChanged: () =>
                          setState(() => _lastNameError = null),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              _field(
                controller: emailController,
                label: "Email",
                icon: Icons.email_outlined,
                error: _emailError,
                validator: (v) {
                  if (v == null || v.isEmpty) return "Email wajib diisi";
                  if (!v.contains('@')) return "Email tidak valid";
                  return null;
                },
                onChanged: () => setState(() => _emailError = null),
              ),

              const SizedBox(height: 18),

              _field(
                controller: phoneController,
                label: "No HP",
                icon: Icons.phone_outlined,
                keyboard: TextInputType.phone,
                error: _phoneError,
                validator: (v) {
                  if (v == null || v.isEmpty) return "No HP wajib diisi";
                  if (!RegExp(r'^[0-9]+$').hasMatch(v)) return "Hanya angka";
                  if (v.length < 8) return "Minimal 8 digit";
                  return null;
                },
                onChanged: () => setState(() => _phoneError = null),
              ),

              const SizedBox(height: 18),

              _field(
                controller: passwordController,
                label: "Password",
                icon: Icons.lock_outline,
                obscure: _hidePassword,
                error: _passwordError,
                suffix: IconButton(
                  icon: Icon(
                      _hidePassword ? Icons.visibility_off : Icons.visibility),
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return "Password wajib diisi";
                  if (v.length < 6) return "Minimal 6 karakter";
                  return null;
                },
                onChanged: () => setState(() => _passwordError = null),
              ),

              const SizedBox(height: 18),

              _field(
                controller: confirmPasswordController,
                label: "Konfirmasi Password",
                icon: Icons.lock_outline,
                obscure: _hideConfirmPassword,
                error: _confirmError,
                suffix: IconButton(
                  icon: Icon(_hideConfirmPassword
                      ? Icons.visibility_off
                      : Icons.visibility),
                  onPressed: () => setState(
                          () => _hideConfirmPassword = !_hideConfirmPassword),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return "Konfirmasi wajib diisi";
                  }
                  if (v != passwordController.text) {
                    return "Password tidak sama";
                  }
                  return null;
                },
                onChanged: () => setState(() => _confirmError = null),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3C3940),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _loading ? null : _handleRegister,
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                    "Daftar",
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Sudah punya akun? ",
                      style: GoogleFonts.poppins(fontSize: 13)),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Text(
                      "Masuk",
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF263A79),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= REUSABLE FIELD (TAMPILAN SAMA PERSIS) =================
  Widget _field({
    required TextEditingController controller,
    required String label,
    String? error,
    IconData? icon,
    Widget? suffix,
    bool obscure = false,
    TextInputType? keyboard,
    String? Function(String?)? validator,
    required VoidCallback onChanged,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      validator: validator,
      onChanged: (_) => onChanged(),
      decoration: InputDecoration(
        labelText: label,
        errorText: error,
        filled: true,
        fillColor: Colors.white,
        prefixIcon: icon != null ? Icon(icon) : null,
        suffixIcon: suffix,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.black12),
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.black26),
          borderRadius: BorderRadius.circular(8),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.red),
          borderRadius: BorderRadius.circular(8),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.red),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
