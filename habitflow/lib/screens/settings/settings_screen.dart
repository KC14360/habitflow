import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/notification_service.dart';
import '../../services/local_storage_service.dart';
import '../../utils/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tp = context.watch<ThemeProvider>();
    final storage = LocalStorageService();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Appearance', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              title: const Text('Dark Mode'),
              subtitle: const Text('Switch between light and dark theme'),
              secondary: const Icon(Icons.dark_mode_rounded),
              value: tp.isDarkMode,
              onChanged: (_) => tp.toggleTheme(),
            ),
          ),
          const SizedBox(height: 24),
          Text('Notifications', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Push Notifications'),
                  subtitle: const Text('Receive habit reminders'),
                  secondary: const Icon(Icons.notifications_rounded),
                  value: storage.notificationsEnabled,
                  onChanged: (v) async {
                    await storage.setNotificationsEnabled(v);
                    if (v) {
                      await NotificationService().requestPermissions();
                    } else {
                      await NotificationService().cancelAll();
                    }
                    // Force rebuild
                    (context as Element).markNeedsBuild();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('About', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(title: const Text('Version'), trailing: Text(AppConstants.appVersion, style: theme.textTheme.bodySmall)),
                const Divider(height: 1),
                ListTile(title: const Text('Terms of Service'), trailing: const Icon(Icons.chevron_right), onTap: () {}),
                const Divider(height: 1),
                ListTile(title: const Text('Privacy Policy'), trailing: const Icon(Icons.chevron_right), onTap: () {}),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Center(child: Text('Made with ❤️ by HabitFlow', style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}
