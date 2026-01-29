import 'package:flutter/material.dart';
import 'app_navigator.dart';
import 'profile.dart';
import 'splashscreen.dart';
import 'onboard.dart';
import 'login.dart';
import 'forgotpassword.dart';
import 'resetpassword.dart';
import 'dashboard.dart';
import 'order.dart';
import 'riwayat.dart';
import 'pusatbantuan.dart';
import 'piliharmada.dart';
import 'asuransi.dart';
import 'payment.dart';
import 'lacak.dart';
import 'editprofile.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: rootNavigatorKey, // ✅ WAJIB
      debugShowCheckedModeBanner: false,
      initialRoute: '/splashscreen',
      routes: {
        '/splashscreen': (context) => SplashScreen(),
        '/onboard': (context) => Onboard(),
        '/login': (context) => Login(),
        '/forgot': (context) => ForgotPasswordPage(),
        '/reset-password': (context) => ResetPasswordPage(),

        // MAIN PAGES
        '/': (context) => const DashboardPage(),
        '/dashboard': (context) => const DashboardPage(),
        '/order': (context) => const OrderPage(),
        '/lacak': (context) => const LacakPage(),
        '/riwayat': (context) => const RiwayatPage(),
        '/bantuan': (context) => const BantuanPage(),
        '/profile': (context) => const ProfilePage(),

        // FLOW PAGES
        '/piliharmada': (context) => const PilihArmadaPage(),
        '/asuransi': (context) => const AsuransiPage(),
        '/payment': (context) => const PaymentPage(),
        '/edit-profile' : (context) => const EditProfilePage(),
      },
    );
  }
}
