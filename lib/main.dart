import 'package:flutter/material.dart';
import 'splashscreen.dart';
import 'onboard.dart';
import 'login.dart';
import 'forgotpassword.dart';
import 'resetpassword.dart';
import 'dashboard.dart';
import 'order.dart';
import 'pusatbantuan.dart';
import 'keteranganbarang.dart';
import 'piliharmada.dart';
import 'asuransi.dart';
import 'payment.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/splashscreen',
      routes: {
        '/splashscreen': (context) => SplashScreen(),
        '/onboard': (context) => Onboard(),
        '/login': (context) => Login(),
        '/forgot': (context) => ForgotPasswordPage(),
        '/reset-password': (context) => ResetPasswordPage(),
        '/': (context) => const DashboardPage(),
        '/dashboard': (context) => const DashboardPage(),
        '/bantuan': (context) => const BantuanPage(),
        '/order': (context) => const OrderPage(),
        '/keteranganbarang': (context) => const KeteranganBarangPage(),
        '/piliharmada': (context) => const PilihArmadaPage(),
        '/asuransi': (context) => const AsuransiPage(),
        '/payment': (context) => const PaymentPage(),
      },
    );
  }
}