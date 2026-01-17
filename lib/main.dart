import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Pastikan ini ada
import 'screens/intro/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Koperasi App',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        primaryColor: const Color(0xFF0061F2),
        // Ini yang bikin font jadi Poppins semua
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0061F2),
          primary: const Color(0xFF0061F2),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
