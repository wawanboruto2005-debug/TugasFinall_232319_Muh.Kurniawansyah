import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'penyimpanan_screen.dart';
import 'barang_masuk_screen.dart';
import 'barang_keluar_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const PenyimpananScreen(),
    const BarangMasukScreen(),
    const BarangKeluarScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Menjaga konsistensi background aplikasi
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B), // Warna Slate Card yang senada
          border: Border(
            top: BorderSide(
              color: Colors.white.withOpacity(0.06), // Garis pembatas atas yang tipis dan mewah
              width: 1.2,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, -4), // Memberikan efek kedalaman/shadow ke atas
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: Colors.transparent, // Dibuat transparan agar mengikuti dekorasi Container
          elevation: 0,
          selectedItemColor: const Color(0xFF38BDF8), // Electric Cyan untuk item aktif
          unselectedItemColor: Colors.white.withOpacity(0.35), // Abu-abu pudar premium untuk item tidak aktif
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12,
            letterSpacing: 0.5,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 11,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded), // Ikon berubah solid saat aktif
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.storage_outlined),
              activeIcon: Icon(Icons.storage_rounded),
              label: 'Penyimpanan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.unarchive_outlined),
              activeIcon: Icon(Icons.unarchive_rounded),
              label: 'Masuk',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.archive_outlined),
              activeIcon: Icon(Icons.archive_rounded),
              label: 'Keluar',
            ),
          ],
        ),
      ),
    );
  }
}