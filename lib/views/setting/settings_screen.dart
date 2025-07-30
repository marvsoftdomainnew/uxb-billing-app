import 'package:billing_app/constants/app_colors.dart';
import 'package:billing_app/widgets/custom_appBar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../viewmodels/app_state_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool isGstEnabled = false;
  bool isKotEnabled = true;
  bool isPrintCustomerDetails = true;
  bool isShowLogoOnBill = true;
  bool isAutoPrintOnOrder = false;
  bool isDarkMode = false;
  final appState = Get.find<AppStateController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Settings',
        showBack: true,
        onBack: () => Navigator.of(context).pop(),
      ),
      body: ListView(
        children: [
          _buildSettingTile(
            title: 'GST',
            description: 'Include GST in billing and tax invoices.',
            icon: Icons.receipt_long,
            value: isGstEnabled,
            onChanged: (val) async {
              if (val) {
                final result = await _showGstInputDialog(context);
                if (result != null) {
                  setState(() {
                    isGstEnabled = true;
                    appState.setCgst(result['cgst']!);
                    appState.setSgst(result['sgst']!);
                  });
                }
              } else {
                setState(() => isGstEnabled = false);
              }
            },

          ),
          // _buildSettingTile(
          //   title: 'KOT',
          //   description: 'Enable Kitchen Order Ticket (KOT) printing.',
          //   icon: Icons.kitchen,
          //   value: isKotEnabled,
          //   onChanged: (val) => setState(() => isKotEnabled = val),
          // ),
          // _buildSettingTile(
          //   title: 'Customer Details',
          //   description: 'Show customer name and phone on the bill.',
          //   icon: Icons.person_outline,
          //   value: isPrintCustomerDetails,
          //   onChanged: (val) => setState(() => isPrintCustomerDetails = val),
          // ),
          // _buildSettingTile(
          //   title: 'Show Logo',
          //   description: 'Print business logo on the receipt.',
          //   icon: Icons.image_outlined,
          //   value: isShowLogoOnBill,
          //   onChanged: (val) => setState(() => isShowLogoOnBill = val),
          // ),
          // _buildSettingTile(
          //   title: 'Auto Print',
          //   description: 'Auto print receipt after order is placed.',
          //   icon: Icons.print,
          //   value: isAutoPrintOnOrder,
          //   onChanged: (val) => setState(() => isAutoPrintOnOrder = val),
          // ),
          // Obx(() => _buildSettingTile(
          //   title: 'Dark Mode',
          //   description: 'Enable dark theme for better visibility.',
          //   icon: Icons.dark_mode,
          //   value: appState.themeMode.value == ThemeMode.dark,
          //   onChanged: (val) {
          //     appState.toggleTheme(val);
          //   },
          // )),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required String title,
    required String description,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Container(
        height: 40,
        width: 40,
        decoration: const BoxDecoration(
          color: AppColors.extraLightestPrimary,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontSize: 20)),
      subtitle: Text(
        description,
        style: TextStyle(
          color: AppColors.hintTextGrey,
          fontSize: 12,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.successGreen,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  Future<Map<String, String>?> _showGstInputDialog(BuildContext context) async {
    final TextEditingController sgstController = TextEditingController();
    final TextEditingController cgstController = TextEditingController();
    final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

    return await showDialog<Map<String, String>>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Set GST Rates"),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: sgstController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "SGST (%)",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'SGST is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: cgstController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "CGST (%)",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'CGST is required';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: const Text("Save"),
              onPressed: () {
                if (_formKey.currentState?.validate() ?? false) {
                  Navigator.of(context).pop({
                    'sgst': sgstController.text.trim(),
                    'cgst': cgstController.text.trim(),
                  });
                }
              },
            ),
          ],
        );
      },
    );
  }


}
