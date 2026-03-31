import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../history/presentation/pages/history_page.dart';
import '../pets/presentation/pages/pets_page.dart';
import '../services/presentation/pages/home_page.dart';
import '../wallet/presentation/pages/wallet_page.dart';

/// Root shell with bottom navigation for the four main tabs.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  static const _pages = [
    HomePage(),
    HistoryPage(),
    PetsPage(),
    WalletPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        indicatorColor: AppColors.primary.withValues(alpha: 0.15),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.primary),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon:
                Icon(Icons.history_rounded, color: AppColors.primary),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets_rounded, color: AppColors.primary),
            label: 'Pets',
          ),
          NavigationDestination(
            icon: Icon(Icons.wallet_outlined),
            selectedIcon:
                Icon(Icons.wallet_rounded, color: AppColors.primary),
            label: 'Wallet',
          ),
        ],
      ),
    );
  }
}
