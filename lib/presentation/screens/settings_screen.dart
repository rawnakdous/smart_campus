import 'package:flutter/material.dart';

import '../../app/app_scope.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final state = controller.value;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1F4D),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 10, 18, 10),
              child: Text(
                'Settings',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F3F8),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 23,
                            backgroundImage: NetworkImage(state.userAvatarUrl),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.userName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1A2439),
                                  ),
                                ),
                                Text(
                                  state.userEmail,
                                  style: const TextStyle(
                                    color: Color(0xFF7A869E),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _SwitchTile(
                      icon: Icons.notifications_none_rounded,
                      title: 'Notifications',
                      value: state.notificationsEnabled,
                      onChanged: controller.setNotificationsEnabled,
                    ),
                    _SettingTile(
                      icon: Icons.dark_mode_outlined,
                      title: 'Appearance',
                      subtitle: _themeLabel(state.themeMode),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _pickTheme(context),
                    ),
                    _SettingTile(
                      icon: Icons.language_rounded,
                      title: 'Language',
                      subtitle: state.language,
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _pickLanguage(context),
                    ),
                    _SwitchTile(
                      icon: Icons.cloud_off_rounded,
                      title: 'Offline Mode',
                      subtitle: state.offlineMode
                          ? 'Using cached data only. Edits sync when disabled.'
                          : 'Online. Cached data is ready for offline use.',
                      value: state.offlineMode,
                      onChanged: controller.setOfflineMode,
                    ),
                    _SettingTile(
                      icon: Icons.sync_rounded,
                      title: state.offlineMode
                          ? 'Reload Cached Data'
                          : 'Sync Latest Campus Data',
                      subtitle: state.lastSync == null
                          ? 'No sync completed yet'
                          : 'Last sync: ${_formatLastSync(state.lastSync!)}',
                      trailing: state.busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.chevron_right_rounded),
                      onTap: state.busy
                          ? () {}
                          : () => controller.refreshCampusData(showLoader: true),
                    ),
                    _SettingTile(
                      icon: Icons.info_outline_rounded,
                      title: 'About App',
                      subtitle: 'v1.0.0',
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _showAboutDialog(context),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: () => controller.logout(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFE75463),
                        side: const BorderSide(color: Color(0xFFF0B8BF)),
                        minimumSize: const Size(double.infinity, 46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Logout',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  String _formatLastSync(DateTime dateTime) {
    final local = dateTime.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} $hour:$minute';
  }

  Future<void> _pickTheme(BuildContext context) async {
    final controller = AppScope.of(context);
    final selected = await showModalBottomSheet<ThemeMode>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('System'),
                onTap: () => Navigator.pop(sheetContext, ThemeMode.system),
              ),
              ListTile(
                title: const Text('Light'),
                onTap: () => Navigator.pop(sheetContext, ThemeMode.light),
              ),
              ListTile(
                title: const Text('Dark'),
                onTap: () => Navigator.pop(sheetContext, ThemeMode.dark),
              ),
            ],
          ),
        );
      },
    );
    if (selected != null) {
      await controller.setThemeMode(selected);
    }
  }

  Future<void> _pickLanguage(BuildContext context) async {
    final controller = AppScope.of(context);
    final language = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('English'),
                onTap: () => Navigator.pop(sheetContext, 'English'),
              ),
              ListTile(
                title: const Text('French'),
                onTap: () => Navigator.pop(sheetContext, 'French'),
              ),
              ListTile(
                title: const Text('Arabic'),
                onTap: () => Navigator.pop(sheetContext, 'Arabic'),
              ),
            ],
          ),
        );
      },
    );
    if (language != null) {
      await controller.setLanguage(language);
    }
  }

  Future<void> _showAboutDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('About SmartCampus'),
        content: const Text(
          'SmartCampus Companion v1.0.0\n\n'
          'This app helps students manage schedules, announcements, events, '
          'and campus navigation in one place.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.trailing,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF28324A)),
        title: Text(
          title,
          style: const TextStyle(
            color: Color(0xFF1E273B),
            fontWeight: FontWeight.w600,
            fontSize: 14.5,
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle!,
                style: const TextStyle(
                  color: Color(0xFF79859D),
                  fontSize: 12.8,
                ),
              ),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final bool value;
  final Future<void> Function(bool) onChanged;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF28324A)),
        title: Text(
          title,
          style: const TextStyle(
            color: Color(0xFF1E273B),
            fontWeight: FontWeight.w600,
            fontSize: 14.5,
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle!,
                style: const TextStyle(
                  color: Color(0xFF79859D),
                  fontSize: 12.8,
                ),
              ),
        trailing: Switch(
          value: value,
          onChanged: (checked) => onChanged(checked),
        ),
      ),
    );
  }
}
