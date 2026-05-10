import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'task_screen.dart';
import 'settings_screen.dart';
import '../widgets/back_blocker.dart';

// ============================================================
// MainScreen: wrapper Bottom Navigation Bar
// Menu: Beranda | Tugas | Pengaturan
// ============================================================

class MainScreen extends StatefulWidget {
  final String username;
  const MainScreen({super.key, required this.username});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0; // tab aktif

  // Key untuk refresh dari luar (misal setelah tambah tugas)
  final GlobalKey<HomeScreenState> _homeKey = GlobalKey<HomeScreenState>();

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomeScreen(key: _homeKey, username: widget.username),
      TaskScreen(onTaskChanged: _refreshHome),
      const SettingsScreen(),
    ];
  }

  // Dipanggil saat tugas berubah supaya beranda ikut refresh
  void _refreshHome() {
    _homeKey.currentState?.loadData();
  }

  @override
  Widget build(BuildContext context) {
    return BackBlocker(
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            boxShadow: [
              BoxShadow(
                color: AppColors.skyBlue.withOpacity(0.12),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(
                    index: 0,
                    icon: Icons.home_rounded,
                    label: 'ProgressKu',
                  ),
                  _buildNavItem(
                    index: 1,
                    icon: Icons.task_alt_rounded,
                    label: 'Tugas',
                  ),
                  _buildNavItem(
                    index: 2,
                    icon: Icons.settings_rounded,
                    label: 'Pengaturan',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isActive = _currentIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          // Background aktif: biru sky transparan
          color: isActive
              ? AppColors.skyBlue.withOpacity(0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? AppColors.skyBlue : AppColors.textHint,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight:
                    isActive ? FontWeight.w700 : FontWeight.w400,
                color: isActive
                    ? AppColors.skyBlue
                    : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}