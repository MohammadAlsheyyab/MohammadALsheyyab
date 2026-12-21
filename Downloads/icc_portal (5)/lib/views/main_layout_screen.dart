import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../viewmodels/bootcamp_view_model.dart';
import '../viewmodels/notification_view_model.dart';
import '../widgets/notification_bell.dart';
import 'home_screen.dart';
import 'assets_screen.dart';
import 'bootcamps_screen.dart';
import 'admin_screen.dart';
import 'education/majors_screen.dart';
import 'settings_screen.dart';

class MainLayoutScreen extends StatefulWidget {
  const MainLayoutScreen({super.key});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    AssetsScreen(),
    BootcampsScreen(),
    MajorsScreen(),
    AdminScreen(),
  ];

  final List<String> _titles = const [
    'الرئيسية',
    'الأصول التقنية',
    'المعسكرات',
    'المصادر التعليمية',
    'الإدارة',
  ];

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      final bootcamps = context.read<BootcampViewModel>().allBootcamps;
      context.read<NotificationViewModel>().syncBootcampReminders(bootcamps);
    });
  }

  void _onItemTapped(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 46,
        leading: Padding(
          padding: const EdgeInsets.only(right: 4, left: 8),
          child: Image.asset('assets/images/icc_logo_mark.png'),
        ),
        title: Text(_titles[_currentIndex]),
        actions: [
          const NotificationBell(),
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: AppConstants.defaultAnimationMs),
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.devices_other_outlined),
            selectedIcon: Icon(Icons.devices_other_rounded),
            label: 'الأصول',
          ),
          NavigationDestination(
            icon: Icon(Icons.code_outlined),
            selectedIcon: Icon(Icons.code_rounded),
            label: 'المعسكرات',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'المصادر',
          ),
          NavigationDestination(
            icon: Icon(Icons.admin_panel_settings_outlined),
            selectedIcon: Icon(Icons.admin_panel_settings_rounded),
            label: 'الإدارة',
          ),
        ],
      ),
    );
  }
}
