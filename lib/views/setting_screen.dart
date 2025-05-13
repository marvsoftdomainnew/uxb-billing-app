import 'package:billing_app/views/profile/profile_screen.dart';
import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  final List<_SettingItem> settingsOptions = const [
    _SettingItem(icon: Icons.person, label: "Profile Settings"),
    _SettingItem(icon: Icons.receipt, label: "Billing Settings"),
    _SettingItem(icon: Icons.print, label: "Print Settings"),
    _SettingItem(icon: Icons.discount, label: "Loyalty Discount Settings"),
    _SettingItem(icon: Icons.group_add, label: "Get More Customers Setting"),
    _SettingItem(icon: Icons.people, label: "Staff Setting"),
    _SettingItem(icon: Icons.cloud_upload, label: "Upload Data"),
    _SettingItem(icon: Icons.upload_file, label: "Upload Parties"),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
   
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.separated(
          itemCount: settingsOptions.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = settingsOptions[index];
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ListTile(
                leading: Icon(item.icon, color: Colors.deepPurple),
                title: Text(
                  item.label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                onTap: () {
                  if (item.label == "Profile Settings") {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  }
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SettingItem {
  final IconData icon;
  final String label;

  const _SettingItem({required this.icon, required this.label});
}
