import 'package:flutter/material.dart';
import 'package:pa_mobile/screens/home_screen.dart';
import 'package:pa_mobile/screens/history_screen.dart';
import 'package:pa_mobile/screens/profile_screen.dart';

class MainNavigation extends StatefulWidget {
  final int initialIndex;
  final String username;

  const MainNavigation({
    super.key,
    this.initialIndex = 0,
    required this.username,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  late int _currentIndex;

  // Kita buat GlobalKey agar History bisa di-refresh otomatis saat tab dipilih
  final GlobalKey<HistoryScreenState> _historyKey =
      GlobalKey<HistoryScreenState>();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF1E88E5);

    // Ketiga halaman utama aplikasi
    final pages = [
      HomeScreen(username: widget.username),
      HistoryScreen(key: _historyKey),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: blue,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });

          // 🔹 Kalau tab History diklik, auto refresh datanya
          if (index == 1) {
            _historyKey.currentState?.refreshData();
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
