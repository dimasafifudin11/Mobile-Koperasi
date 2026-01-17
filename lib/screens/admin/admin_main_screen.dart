import 'package:flutter/material.dart';
import '../../widgets/admin_bottom_nav.dart';
import 'admin_dashboard.dart';
import 'input_simpanan.dart';
import 'verifikasi_pinjaman.dart';
import 'admin_profile.dart'; // Nanti dibuat simple aja

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const AdminDashboard(),
    const InputSimpananScreen(),
    const VerifikasiPinjamanScreen(),
    const AdminProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: AdminBottomNav(
        selectedIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
