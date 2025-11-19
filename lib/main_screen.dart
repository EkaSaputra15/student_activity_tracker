// lib/main_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'home_page.dart';
import 'add_activity_page.dart';
import 'profile_page.dart';
import 'model/activity_model.dart'; // Import ThemeNotifier

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _widgetOptions = <Widget>[
    const HomePage(),
    const ProfilePage(),
  ];

  // [BARU] FUNGSI _buildThemeToggle untuk MainScreen
  Widget _buildThemeToggle(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return PopupMenuButton<ThemeMode>(
      // Menggunakan ikon design_services_rounded (atau ikon yang disukai)
      icon: Icon(Icons.design_services_rounded, color: primaryColor),
      onSelected: (ThemeMode result) => themeNotifier.setThemeMode(result),
      itemBuilder: (BuildContext context) => <PopupMenuEntry<ThemeMode>>[
        const PopupMenuItem<ThemeMode>(
            value: ThemeMode.light, child: Text('Mode Cerah (Light)')),
        const PopupMenuItem<ThemeMode>(
            value: ThemeMode.dark, child: Text('Mode Gelap (Dark)')),
      ],
    );
  }

  void _onItemTapped(int index) {
    // Logic lama yang memisahkan navigasi AddActivityPage
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AddActivityPage()),
      );
    } else {
      setState(() {
        // Jika 0 (Home), maka 0. Jika 2 (Tentang Aplikasi/ProfilePage), maka 1
        _selectedIndex = index == 0 ? 0 : 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final surfaceColor = Theme.of(context).colorScheme.surface;

    // Menentukan widget yang ditampilkan berdasarkan index BottomNav
    Widget currentBody;
    if (_selectedIndex == 0) {
      currentBody = const HomePage();
    } else {
      currentBody = const ProfilePage();
    }

    // Perhatikan: AppBar dipindahkan ke HomePage, jadi kita akan mengembalikan struktur MainScreen lama
    // dan memastikan bahwa HomePage tidak memiliki leading, atau membiarkan HomePage tetap memiliki AppBar-nya sendiri.

    // Karena HomePage sudah memiliki AppBar, kita tidak bisa menambahkan leading di sini.
    // Saya akan memindahkan _buildThemeToggle ke AppBar di HomePage.
    // Jika Anda ingin _buildThemeToggle hanya ada di HomePage, silakan lihat modifikasi di bagian HomePage di bawah.

    return Scaffold(
      body: Center(
        child: currentBody, // Menampilkan HomePage atau ProfilePage
      ),
      // BottomNavigationBar
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30.0),
            topRight: Radius.circular(30.0),
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.3),
              blurRadius: 25,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        child: BottomNavigationBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: primaryColor,
          unselectedItemColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.flash_on_rounded),
              label: 'Daftar aktivitas',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_rounded),
              label: 'Tambah Aktivitas Baru',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.terminal_rounded),
              label: 'Tentang Aplikasi',
            ),
          ],
          // currentIndex: _selectedIndex == 0 ? 0 : 2, // Logic lama
          currentIndex: _selectedIndex == 0 ? 0 : 2, // Index 0 -> Home, Index 1 -> Add (skip), Index 2 -> ProfilePage
          onTap: (index) => _onItemTapped(index),
        ),
      ),
    );
  }
}