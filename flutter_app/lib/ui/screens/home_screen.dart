import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'insights_screen.dart';
import 'quran_hub_screen.dart';
import 'settings_screen.dart';
import 'qibla_screen.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../../providers/salah_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    if (kIsWeb) return;
    try {
      final permissions = <Permission>[
        Permission.locationWhenInUse,
        Permission.notification,
        if (defaultTargetPlatform == TargetPlatform.android)
          Permission.scheduleExactAlarm,
      ];
      Map<Permission, PermissionStatus> statuses = await permissions.request();

      if (statuses[Permission.locationWhenInUse] == PermissionStatus.granted) {
        if (mounted) {
          Provider.of<SalahProvider>(context, listen: false).fetchCurrentLocation();
        }
      }
    } catch (_) {
      // Permission request fallback
    }
  }

  static const List<Widget> _widgetOptions = <Widget>[
    DashboardScreen(),
    QuranHubScreen(),
    InsightsScreen(),
    SettingsScreen(),
    QiblaScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0E10),
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0D0D0E),
          border: Border(top: BorderSide(color: Color(0xFF1C1C1F), width: 0.8)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.access_time_rounded),
              _buildNavItem(1, Icons.menu_book_rounded),
              _buildNavItem(2, Icons.alarm_rounded),
              _buildNavItem(3, Icons.language_rounded),
              _buildNavItem(4, Icons.explore_rounded),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E2832) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          color: isSelected ? const Color(0xFF3A9AD9) : Colors.white54,
          size: 24,
        ),
      ),
    );
  }
}
