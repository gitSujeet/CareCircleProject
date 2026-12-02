import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/medicines/presentation/medicines_screen.dart';
import '../features/profiles/application/profile_providers.dart';
import '../features/profiles/domain/care_profile.dart';
import '../features/schedule/presentation/today_screen.dart';
import 'theme/app_theme.dart';

class CareCircleShell extends ConsumerStatefulWidget {
  const CareCircleShell({super.key});

  @override
  ConsumerState<CareCircleShell> createState() => _CareCircleShellState();
}

class _CareCircleShellState extends ConsumerState<CareCircleShell> {
  int _selectedIndex = 0;
  int? _selectedProfileId;

  static const _tabs = [
    _TabItem('Today', Icons.today_outlined, Icons.today),
    _TabItem('Medicines', Icons.medication_outlined, Icons.medication),
    _TabItem('History', Icons.history_outlined, Icons.history),
    _TabItem('Settings', Icons.settings_outlined, Icons.settings),
  ];

  @override
  Widget build(BuildContext context) {
    final profilesState = ref.watch(profilesProvider);
    return profilesState.when(
      loading:
          () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
      error:
          (error, stackTrace) => Scaffold(
            body: Center(
              child: TextButton.icon(
                onPressed: () => ref.invalidate(profilesProvider),
                icon: const Icon(Icons.refresh),
                label: const Text('Could not load profiles. Try again.'),
              ),
            ),
          ),
      data: (profiles) {
        if (profiles.isEmpty) {
          return const Scaffold(
            body: Center(child: Text('Add a profile to get started.')),
          );
        }
        final profile = profiles.firstWhere(
          (item) => item.id == _selectedProfileId,
          orElse: () => profiles.first,
        );
        return _buildShell(profile, profiles);
      },
    );
  }

  Widget _buildShell(
    CareProfile profile,
    List<CareProfile> profiles,
  ) => Scaffold(
    appBar: AppBar(
      backgroundColor: AppTheme.canvas,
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
              color: AppTheme.brand,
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
        PopupMenuButton<int>(
          tooltip: 'Choose profile',
          onSelected: (value) {
            if (value == -1) {
              _addProfile();
            } else {
              setState(() => _selectedProfileId = value);
            }
          },
          itemBuilder:
              (context) => [
                for (final item in profiles)
                  PopupMenuItem(
                    value: item.id,
                    child: Row(
                      children: [
                        Icon(
                          item.id == profile.id
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 18,
                          color: AppTheme.brand,
                        ),
                        const SizedBox(width: 10),
                        Text(item.displayName),
                      ],
                    ),
                  ),
                const PopupMenuDivider(),
                const PopupMenuItem<int>(
                  value: -1,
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
                    profile.displayName.isEmpty
                        ? '?'
                        : profile.displayName[0].toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF286E67),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Text(profile.displayName, style: const TextStyle(fontSize: 12)),
                const SizedBox(width: 3),
                const Icon(Icons.keyboard_arrow_down, size: 17),
              ],
            ),
          ),
        ),
      ],
    ),
    body: switch (_selectedIndex) {
      0 => TodayScreen(profileId: profile.id, profileName: profile.displayName),
      1 => MedicinesScreen(profile: profile),
      _ => _PlaceholderTab(title: _tabs[_selectedIndex].label),
    },
    bottomNavigationBar: NavigationBar(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) => setState(() => _selectedIndex = index),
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

  Future<void> _addProfile() async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => const _AddProfileDialog(),
    );
    if (name == null || name.isEmpty || !mounted) return;
    try {
      final profile = await ref
          .read(profilesProvider.notifier)
          .addProfile(name);
      if (mounted) setState(() => _selectedProfileId = profile.id);
    } catch (_) {
      if (!mounted) return;
      // The controller logs the failure; keep the UI message non-sensitive.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not add the profile. Try again.')),
      );
    }
  }
}

class _AddProfileDialog extends StatefulWidget {
  const _AddProfileDialog();

  @override
  State<_AddProfileDialog> createState() => _AddProfileDialogState();
}

class _AddProfileDialogState extends State<_AddProfileDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_controller.text.trim());

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add a profile'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      decoration: const InputDecoration(labelText: 'Name'),
      onSubmitted: (_) => _submit(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Add')),
    ],
  );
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
