import 'package:flutter/material.dart';
import '../../widgets/custom_bottom_nav.dart'; // Import widget yg tadi dibuat
import 'dashboard_screen.dart';
import 'riwayat_screen.dart';
import 'ajukan_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // Daftar Halaman sesuai urutan Bottom Nav
  final List<Widget> _pages = [
    const DashboardScreen(), // Index 0
    const RiwayatScreen(), // Index 1
    const AjukanScreen(), // Index 2
    const ProfileScreen(), // Index 3
  ];

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Body akan berubah sesuai halaman yang dipilih
      body: _pages[_currentIndex],

      // Panggil Widget Bottom Nav yang udah kita pisah
      bottomNavigationBar: CustomBottomNav(
        selectedIndex: _currentIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
