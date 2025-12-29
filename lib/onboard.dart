import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Onboard extends StatefulWidget {
  const Onboard({super.key});

  @override
  State<Onboard> createState() => _OnboardState();
}

class _OnboardState extends State<Onboard> {

  @override
  void initState() {
    super.initState();

    // ⬇️ Setelah 3 detik langsung ke Login
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 3), () {
        Navigator.pushReplacementNamed(context, '/login');
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Container(
        width: width,
        height: height,
        color: Colors.white,
        child: Stack(
          children: [
            // Background
            Positioned.fill(
              child: Image.asset(
                "assets/onboard.png",
                fit: BoxFit.cover,
              ),
            ),

            // Bubble
            Positioned(
              top: -height * 0.40,
              right: -width * 0.25,
              child: Container(
                width: width * 1.2,
                height: width * 1.2,
                decoration: const ShapeDecoration(
                  color: Color(0x14007BFF),
                  shape: OvalBorder(),
                ),
              ),
            ),

            Positioned(
              top: -height * 0.55,
              left: -width * 0.30,
              child: Container(
                width: width * 1.2,
                height: width * 1.2,
                decoration: const ShapeDecoration(
                  color: Color(0x14007BFF),
                  shape: OvalBorder(),
                ),
              ),
            ),

            // TITLE
            Positioned(
              top: height * 0.28,
              left: 16,
              right: 16,
              child: Text(
                'KIRIM BARENG',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: const Color(0xFF015AA4),
                  fontSize: width * 0.115,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  height: 1.05,
                ),
              ),
            ),

            // SUBTITLE
            Positioned(
              top: height * 0.38,
              left: 16,
              right: 16,
              child: Text(
                'Hemat Patungan Bareng',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: const Color(0xFF1B1F23),
                  fontSize: width * 0.048,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                  height: 1.25,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
