import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import 'events_screen.dart';
import 'home_screen.dart';
import 'map_screen.dart';
import 'schedule_screen.dart';
import 'settings_screen.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final state = controller.value;

    const pages = [
      HomeScreen(),
      ScheduleScreen(),
      CampusMapScreen(),
      EventsScreen(),
      SettingsScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: state.currentTab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.currentTab,
        onDestinationSelected: controller.setTab,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE6EEF8),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_filled), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_rounded),
            label: 'Schedule',
          ),
          NavigationDestination(icon: Icon(Icons.map_rounded), label: 'Map'),
          NavigationDestination(icon: Icon(Icons.event_note_rounded), label: 'Events'),
          NavigationDestination(icon: Icon(Icons.settings_rounded), label: 'Settings'),
        ],
      ),
    );
  }
}

