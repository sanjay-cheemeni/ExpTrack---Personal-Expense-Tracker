import 'package:expence_tracker/core/theme/app_colors.dart';
import 'package:expence_tracker/screens/add_expence_screen.dart';
import 'package:expence_tracker/screens/analytics/analytics_screen.dart';
import 'package:expence_tracker/screens/dashboard/dashboard.dart';
import 'package:expence_tracker/screens/settings/settings_screen.dart';
import 'package:flutter/material.dart';

class BottomNavigation extends StatefulWidget {
  const BottomNavigation({super.key});

  @override
  State<BottomNavigation> createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation> {
  int _currentIndex = 0;

  static final List<Widget> _screens = [
    DashBoardPage(),
    DbTestScreen(),
    AnalyticsScreen(),
    SettingsPage(),
  ];

  static const List<BottomNavigationBarItem> _navItems = [
    BottomNavigationBarItem(
      icon: Icon(Icons.dashboard_outlined),
      activeIcon: Icon(Icons.dashboard),
      label: 'Dashboard',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.add_circle_outline),
      activeIcon: Icon(Icons.add_circle),
      label: 'Expense',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.analytics),
      activeIcon: Icon(Icons.analytics_rounded),
      label: 'Analytics',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.settings_outlined),
      activeIcon: Icon(Icons.settings),
      label: 'Settings',
    ),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: ClipRRect(
  borderRadius: const BorderRadius.only(
    topLeft: Radius.circular(24),
    topRight: Radius.circular(24),
  ),
  child: SizedBox(
    height: 70,
    child: BottomNavigationBar(
      currentIndex: _currentIndex,
      items: _navItems,
      onTap: _onItemTapped,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
      backgroundColor:AppColors.bottomNavbarBackgroundColor,
      selectedItemColor: AppColors.bottomNavbarActiveColor,
      unselectedItemColor:  AppColors.bottomNavbarInActiveColor,
    ),
  ),
),
    );
  }
}