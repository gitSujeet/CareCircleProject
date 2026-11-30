import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/schedule/today_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) =>
      const ProviderScope(child: CareCircleApp());
}

class CareCircleApp extends StatelessWidget {
  const CareCircleApp({super.key});

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF2A8178);
    return MaterialApp(
      title: 'CareCircle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: teal,
          surface: const Color(0xFFF7F8F5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F5),
      ),
      home: const CareCircleHomePage(),
    );
  }
}

class CareCircleHomePage extends StatefulWidget {
  const CareCircleHomePage({super.key});

  @override
  State<CareCircleHomePage> createState() => _CareCircleHomePageState();
}

class _CareCircleHomePageState extends State<CareCircleHomePage> {
  int _selectedIndex = 0;
  String _selectedProfile = 'My reminders';

  static const _tabs = [
    _TabItem('Today', Icons.today_outlined, Icons.today),
    _TabItem('Medicines', Icons.medication_outlined, Icons.medication),
    _TabItem('History', Icons.history_outlined, Icons.history),
    _TabItem('Settings', Icons.settings_outlined, Icons.settings),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8F5),
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFE2F1ED),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: Color(0xFF2A8178),
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'CareCircle',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Choose profile',
            onSelected: (value) {
              if (value == 'add_profile') {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile setup is coming in the next step.'),
                  ),
                );
              } else {
                setState(() => _selectedProfile = value);
              }
            },
            itemBuilder:
                (context) => [
                  for (final profile in ['My reminders', 'Mom'])
                    PopupMenuItem(
                      value: profile,
                      child: Row(
                        children: [
                          Icon(
                            profile == _selectedProfile
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            size: 18,
                            color: const Color(0xFF2A8178),
                          ),
                          const SizedBox(width: 10),
                          Text(profile),
                        ],
                      ),
                    ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<String>(
                    value: 'add_profile',
                    child: Row(
                      children: [
                        Icon(Icons.add, size: 19),
                        SizedBox(width: 9),
                        Text('Add profile'),
                      ],
                    ),
                  ),
                ],
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE6E9E5)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: const Color(0xFFE5F0ED),
                    child: Text(
                      _selectedProfile == 'Mom' ? 'M' : 'A',
                      style: const TextStyle(
                        color: Color(0xFF286E67),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(_selectedProfile, style: const TextStyle(fontSize: 12)),
                  const SizedBox(width: 3),
                  const Icon(Icons.keyboard_arrow_down, size: 17),
                ],
              ),
            ),
          ),
        ],
      ),
      body:
          _selectedIndex == 0
              ? TodayScreen(profileName: _selectedProfile)
              : _PlaceholderTab(title: _tabs[_selectedIndex].label),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected:
            (index) => setState(() => _selectedIndex = index),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE2F1ED),
        destinations: [
          for (final tab in _tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}

class _TabItem {
  const _TabItem(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.construction_outlined,
          size: 34,
          color: Color(0xFF6C837F),
        ),
        const SizedBox(height: 12),
        Text(
          '$title is coming next',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 5),
        const Text('We are building the first CareCircle screens.'),
      ],
    ),
  );
}
