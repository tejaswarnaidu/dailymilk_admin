import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text("🔐 Account Settings", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Divider(),
          _buildTile(context, "Change Password", Icons.lock, () {}),
          _buildTile(context, "Update Email or Phone", Icons.email, () {}),
          _buildTile(context, "Manage Profile Info", Icons.person, () {}),
          _buildTile(context, "Two-Factor Authentication (2FA)", Icons.security, () {}),

          const SizedBox(height: 24),
          const Text("⚙️ App Settings", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Divider(),
          _buildTile(context, "Theme", Icons.brightness_6, () {}),
          _buildTile(context, "Notification Preferences", Icons.notifications_active, () {}),
          _buildTile(context, "Language Selection", Icons.language, () {}),
          _buildTile(context, "Currency Settings", Icons.attach_money, () {}),

          const SizedBox(height: 24),
          const Text("🗃️ Admin Preferences", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Divider(),
          _buildTile(context, "Manage Roles / Permissions", Icons.admin_panel_settings, () {}),
          _buildTile(context, "Auto Logout Timer", Icons.timer, () {}),
          _buildTile(context, "Dashboard Layout Preferences", Icons.view_quilt, () {}),
          _buildTile(context, "Data Sync Settings", Icons.sync, () {}),

          const SizedBox(height: 24),
          const Text("🔔 Notification Settings", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Divider(),
          _buildTile(context, "Order Notifications", Icons.shopping_cart, () {}),
          _buildTile(context, "Low Inventory Alerts", Icons.warning, () {}),
          _buildTile(context, "User Sign-Up Notifications", Icons.person_add, () {}),

          const SizedBox(height: 24),
          const Text("🧹 Maintenance", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Divider(),
          _buildTile(context, "Clear Cache", Icons.cleaning_services, () {}),
          _buildTile(context, "Reset App Preferences", Icons.restart_alt, () {}),
          _buildTile(context, "Re-Sync with Server", Icons.refresh, () {}),

          const SizedBox(height: 24),
          const Text("🔒 Security", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Divider(),
          _buildTile(context, "Lock Screen Timeout", Icons.lock_clock, () {}),
          _buildTile(context, "Biometric Login", Icons.fingerprint, () {}),
          _buildTile(context, "Session Expiry Control", Icons.timer_off, () {}),

          const SizedBox(height: 24),
          const Text("📄 App Info & Support", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Divider(),
          _buildTile(context, "App Version", Icons.info, () {}),
          _buildTile(context, "Terms of Service / Privacy Policy", Icons.description, () {}),
          _buildTile(context, "Contact Support / Feedback", Icons.support_agent, () {}),
          _buildTile(context, "Log Out", Icons.logout, () {
            Navigator.popUntil(context, (route) => route.isFirst);
          }),
        ],
      ),
    );
  }

  Widget _buildTile(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
