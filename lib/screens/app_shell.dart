import 'package:flutter/material.dart';

import 'focus_screen.dart';
import 'home_screen.dart';
import 'shop_screen.dart';
import 'stats_screen.dart';
import 'tasks_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _pages = [
    HomeScreen(),
    TasksScreen(),
    FocusScreen(),
    StatsScreen(),
    ShopScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _index, children: _pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.checklist_rounded), label: 'المهام'),
          NavigationDestination(icon: Icon(Icons.timer_rounded), label: 'التركيز'),
          NavigationDestination(icon: Icon(Icons.insights_rounded), label: 'إنجازي'),
          NavigationDestination(icon: Icon(Icons.storefront_rounded), label: 'المتجر'),
        ],
      ),
    );
  }
}
