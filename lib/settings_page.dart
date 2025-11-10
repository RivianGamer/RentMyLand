import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'login_page.dart'; // to navigate back to login after logout

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _darkMode = false;
  bool _notifications = true;

  Future<void> _logout() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final sessionFile = File('${dir.path}/current_user.json');

      if (sessionFile.existsSync()) {
        await sessionFile.delete();
        debugPrint('✅ Session file deleted: ${sessionFile.path}');
      } else {
        debugPrint('⚠️ No session file found to delete.');
      }

      if (!mounted) return;

      // Navigate back to login and remove all previous routes
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      debugPrint('❌ Error during logout: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 12),
          _buildSectionTitle('General'),
          _buildSwitchTile(
            title: 'Dark Mode',
            subtitle: 'Use dark theme throughout the app',
            value: _darkMode,
            onChanged: (v) => setState(() => _darkMode = v),
            icon: Icons.dark_mode,
          ),
          _buildSwitchTile(
            title: 'Notifications',
            subtitle: 'Receive alerts for new land listings',
            value: _notifications,
            onChanged: (v) => setState(() => _notifications = v),
            icon: Icons.notifications_active,
          ),
          const Divider(height: 30, thickness: 1),
          _buildSectionTitle('Account'),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profile'),
            subtitle: const Text('Manage your account details'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Profile section not implemented yet.'),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout'),
            subtitle: const Text('Sign out from your account'),
            onTap: _logout, // ✅ Functional logout
          ),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'Rent My Land v1.0.0',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.black54,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      title: Text(title),
      subtitle: Text(subtitle),
      secondary: Icon(icon),
      value: value,
      onChanged: onChanged,
    );
  }
}
