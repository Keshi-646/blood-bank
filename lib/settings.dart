import 'package:flutter/material.dart';
import 'core/theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Appearance',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Divider(),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: ThemeController.I.mode,
            builder: (context, mode, _) {
              final isDark = mode == ThemeMode.dark;
              return SwitchListTile(
                title: const Text('Dark Mode'),
                subtitle: Text(isDark ? 'Enabled' : 'Disabled'),
                value: isDark,
                activeColor: Colors.red,
                onChanged: (v) => ThemeController.I.setDark(v),
                secondary: const Icon(Icons.dark_mode),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.phone_android),
            title: const Text('Follow System Theme'),
            subtitle: const Text('Switch automatically with device theme'),
            onTap: () => ThemeController.I.setSystem(),
          ),
        ],
      ),
    );
  }
}
