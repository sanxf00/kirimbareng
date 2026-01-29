import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Onboard extends StatefulWidget {
  const Onboard({super.key});

  @override
  State<Onboard> createState() => _OnboardState();
}

class _OnboardState extends State<Onboard> with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _fadeController;
  late AnimationController _progressController;

  late Animation<double> _float;
  late Animation<double> _fadeIn;
  late Animation<double> _scaleIn;

  @override
  void initState() {
    super.initState();

    // Float Animation Controller (untuk truck icon)
    _floatController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    // Fade Controller
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    // Progress Controller - 10 detik
    _progressController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    );

    _float = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOut,
      ),
    );

    _fadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: Curves.easeIn,
      ),
    );

    _scaleIn = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: Curves.easeOutBack,
      ),
    );

    // Start animations
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fadeController.forward();
      _progressController.forward();

      // Navigate after 10 seconds
      Future.delayed(const Duration(seconds: 10), () {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      });
    });
  }

  @override
  void dispose() {
    _floatController.dispose();
    _fadeController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    final isLandscape = width > height;
    final isSmallScreen = height < 700;
    final effectiveHeight = isLandscape ? width : height;
    final effectiveWidth = isLandscape ? height : width;

    return Scaffold(
      body: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF263A79),
              const Color(0xFF263A79).withOpacity(0.85),
              const Color(0xFF1a2a54),
            ],
          ),
        ),
        child: SafeArea(
          child: isLandscape
              ? SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: _buildContent(width, height, effectiveWidth,
                  effectiveHeight, isSmallScreen, isLandscape),
            ),
          )
              : _buildContent(width, height, effectiveWidth, effectiveHeight,
              isSmallScreen, isLandscape),
        ),
      ),
    );
  }

  Widget _buildContent(double width, double height, double effectiveWidth,
      double effectiveHeight, bool isSmallScreen, bool isLandscape) {
    return Stack(
      children: [
        // Decorative circles - responsive positioning
        Positioned(
          top: -height * 0.12,
          right: -width * 0.25,
          child: FadeTransition(
            opacity: _fadeIn,
            child: Container(
              width: width * 0.75,
              height: width * 0.75,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
        ),

        Positioned(
          bottom: -height * 0.1,
          left: -width * 0.2,
          child: FadeTransition(
            opacity: _fadeIn,
            child: Container(
              width: width * 0.6,
              height: width * 0.6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
        ),

        // Main Content
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: effectiveWidth * 0.08,
            vertical: isLandscape ? effectiveHeight * 0.02 : 0,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!isLandscape) const Spacer(flex: 2),
              if (isLandscape) SizedBox(height: effectiveHeight * 0.05),

              // Floating Truck Icon - responsive size
              AnimatedBuilder(
                animation: _float,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _float.value),
                    child: FadeTransition(
                      opacity: _fadeIn,
                      child: ScaleTransition(
                        scale: _scaleIn,
                        child: Container(
                          padding: EdgeInsets.all(isLandscape
                              ? effectiveWidth * 0.05
                              : effectiveWidth * 0.08),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 25,
                                spreadRadius: 3,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.local_shipping_rounded,
                            size: isLandscape
                                ? effectiveWidth * 0.12
                                : effectiveWidth * 0.22,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),

              SizedBox(
                  height: isLandscape
                      ? effectiveHeight * 0.03
                      : effectiveHeight * 0.05),

              // Title - responsive font size
              FadeTransition(
                opacity: _fadeIn,
                child: ScaleTransition(
                  scale: _scaleIn,
                  child: Text(
                    'KIRIM BARENG',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: isLandscape
                          ? effectiveWidth * 0.06
                          : (isSmallScreen
                          ? effectiveWidth * 0.095
                          : effectiveWidth * 0.11),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      height: 1.1,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.3),
                          offset: const Offset(0, 3),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(
                  height: isLandscape
                      ? effectiveHeight * 0.015
                      : effectiveHeight * 0.025),

              // Subtitle - responsive
              FadeTransition(
                opacity: _fadeIn,
                child: ScaleTransition(
                  scale: _scaleIn,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: effectiveWidth * 0.06,
                      vertical: isLandscape
                          ? effectiveHeight * 0.01
                          : effectiveHeight * 0.012,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.savings_rounded,
                          color: Colors.white,
                          size: isLandscape
                              ? 14
                              : (isSmallScreen ? 16 : 18),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Hemat Patungan Bareng',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: isLandscape
                                  ? effectiveWidth * 0.03
                                  : (isSmallScreen
                                  ? effectiveWidth * 0.038
                                  : effectiveWidth * 0.042),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(
                  height: isLandscape
                      ? effectiveHeight * 0.025
                      : effectiveHeight * 0.04),

              // Fun emoji decorations - responsive
              FadeTransition(
                opacity: _fadeIn,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _emojiBox('📦', effectiveWidth, isSmallScreen || isLandscape),
                    SizedBox(width: effectiveWidth * 0.035),
                    _emojiBox('🚚', effectiveWidth, isSmallScreen || isLandscape),
                    SizedBox(width: effectiveWidth * 0.035),
                    _emojiBox('💰', effectiveWidth, isSmallScreen || isLandscape),
                  ],
                ),
              ),

              if (!isLandscape) const Spacer(flex: 2),
              if (isLandscape) SizedBox(height: effectiveHeight * 0.03),

              // Progress bar with percentage
              FadeTransition(
                opacity: _fadeIn,
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: _progressController,
                      builder: (context, child) {
                        return Text(
                          '${(_progressController.value * 100).toInt()}%',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: isLandscape
                                ? 12
                                : (isSmallScreen ? 14 : 16),
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      },
                    ),
                    SizedBox(
                        height: isLandscape
                            ? effectiveHeight * 0.01
                            : effectiveHeight * 0.015),
                    Container(
                      width: isLandscape
                          ? effectiveWidth * 0.4
                          : effectiveWidth * 0.6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: AnimatedBuilder(
                        animation: _progressController,
                        builder: (context, child) {
                          return FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: _progressController.value,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.5),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(
                        height: isLandscape
                            ? effectiveHeight * 0.01
                            : effectiveHeight * 0.015),
                    Text(
                      'Mempersiapkan aplikasi...',
                      style: GoogleFonts.poppins(
                        color: Colors.white.withOpacity(0.8),
                        fontSize:
                        isLandscape ? 10 : (isSmallScreen ? 11 : 12),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(
                  height: isLandscape
                      ? effectiveHeight * 0.02
                      : effectiveHeight * 0.04),
            ],
          ),
        ),
      ],
    );
  }

  Widget _emojiBox(String emoji, double width, bool isSmall) {
    final size = isSmall ? width * 0.11 : width * 0.13;
    final emojiSize = isSmall ? 22.0 : 26.0;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          emoji,
          style: TextStyle(fontSize: emojiSize),
        ),
      ),
    );
  }
}