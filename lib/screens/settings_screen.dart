import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/hackathon_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HackathonProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Settings", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _sectionHeader("App Settings"),
          const SizedBox(height: 16),
          _switchTile(
            context,
            "Push Notifications",
            "Receive real-time alerts",
            provider.pushNotifications,
            (val) => provider.togglePushNotifications(val),
          ),
          _switchTile(
            context,
            "Email Updates",
            "Receive newsletter & updates",
            provider.emailUpdates,
            (val) => provider.toggleEmailUpdates(val),
          ),
          
          const SizedBox(height: 32),
          _sectionHeader("Appearance"),
          const SizedBox(height: 16),
          _appearanceTile(context, provider),
          
          const SizedBox(height: 32),
          _sectionHeader("Security"),
          const SizedBox(height: 16),
          _navigateTile(context, "Change Password", "", () => _showChangePasswordDialog(context, provider)),
          
          const SizedBox(height: 32),
          _sectionHeader("Support"),
          const SizedBox(height: 16),
          _navigateTile(context, "Privacy Policy", "", () {}),
          _navigateTile(context, "Terms of Service", "", () {}),
          _navigateTile(context, "Report a Bug", "", () {}),
          
          const SizedBox(height: 48),
          const Center(
            child: Text(
              "Version 1.0.0 (Beta)",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF6366F1)));
  }

  Widget _switchTile(BuildContext context, String title, String subtitle, bool value, Function(bool) onChanged) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: .05) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF6366F1),
      ),
    );
  }

  Widget _appearanceTile(BuildContext context, HackathonProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: .05) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        title: const Text("Theme Mode", style: TextStyle(fontWeight: FontWeight.bold)),
        trailing: DropdownButton<ThemeMode>(
          value: provider.themeMode,
          underline: const SizedBox(),
          onChanged: (mode) => provider.setThemeMode(mode!),
          items: const [
            DropdownMenuItem(value: ThemeMode.system, child: Text("System")),
            DropdownMenuItem(value: ThemeMode.light, child: Text("Light")),
            DropdownMenuItem(value: ThemeMode.dark, child: Text("Dark")),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context, HackathonProvider provider) {
    final oldPass = TextEditingController();
    final newPass = TextEditingController();
    final confirmPass = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Change Password"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: oldPass, obscureText: true, decoration: const InputDecoration(labelText: "Old Password")),
              TextField(controller: newPass, obscureText: true, decoration: const InputDecoration(labelText: "New Password")),
              TextField(controller: confirmPass, obscureText: true, decoration: const InputDecoration(labelText: "Confirm Password")),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (newPass.text == confirmPass.text && newPass.text.isNotEmpty) {
                provider.updatePassword(newPass.text);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password updated successfully!")));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Passwords do not match!")));
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  Widget _navigateTile(BuildContext context, String title, String trailingText, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: .05) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailingText.isNotEmpty) 
              Text(trailingText, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}