import 'dart:io';
import 'package:uxb/roots/routes.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../constants/app_colors.dart';
import '../../utils/snackbar_util.dart';
import '../../viewmodels/logout_controller.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  static const _urlMap = {
    "About Uxbill": "https://uxbill.com/about",
    "Terms & Conditions": "https://uxbill.com/terms-conditions",
    "Privacy Policy": "https://uxbill.com/privacy-policy",
    "Contact Us": "https://uxbill.com/contact",
  };

  static void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      SnackbarUtil.showError("Error", "Could not launch URL");
    }
  }

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {

  final LogoutController _logoutController = Get.put(LogoutController());
  final List<_SettingItem> settingsOptions = const [
    _SettingItem(icon: Icons.person_2_outlined, label: "Profile"),
    // _SettingItem(icon: Icons.settings_outlined, label: "Settings"),
    _SettingItem(icon: Icons.subscriptions_outlined, label: "Subscription History"),
  ];

  final List<_SettingItem> infoOptions = const [
    _SettingItem(icon: Icons.info_outline, label: "About Uxbill"),
    _SettingItem(icon: Icons.description_outlined, label: "Terms & Conditions"),
    _SettingItem(icon: Icons.privacy_tip_outlined, label: "Privacy Policy"),
    _SettingItem(icon: Icons.support_agent_outlined, label: "Contact Us"),
    _SettingItem(icon: Icons.logout, label: "Logout"),
  ];

  void _handleTap(BuildContext context, String label) {
    switch (label) {
      case "Profile":
        Get.toNamed(AppRoutes.profile);
        break;
      case "Subscription History":
        Get.toNamed(AppRoutes.subscriptionHistory);
        break;
      // case "Settings":
      //   Get.toNamed(AppRoutes.settings);
      //   break;
      case "Logout":
        _showLogoutDialog(context);
        break;
      default:
        final url = SettingScreen._urlMap[label];
        if (url != null) {
          SettingScreen._launchURL(url);
        }
        break;
    }
  }

  Widget _buildCardGroup(List<_SettingItem> items, BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.extraLightestPrimary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lighterPrimary, width: 1.5),
      ),
      child: Column(
        children: items.map((item) {
          return _buildListTile(
            icon: item.icon,
            title: item.label,
            onTap: () => _handleTap(context, item.label),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.black,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ...settingsOptions.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: SettingCard(
                icon: item.icon,
                label: item.label,
                onTap: () => _handleTap(context, item.label),
              ),
            )),
            _buildCardGroup(infoOptions, context),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    if (Platform.isIOS) {
      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text("Confirm Logout"),
          content: const Text("Are you sure you want to logout?"),
          actions: [
            CupertinoDialogAction(
              child: const Text("Cancel"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              child: const Text("Logout"),
              onPressed: () {
                Navigator.of(context).pop();
                _logoutController.logoutUser();
              },
            ),
          ],
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Confirm Logout"),
          content: const Text("Are you sure you want to logout?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _logoutController.logoutUser();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text("Logout"),
            ),
          ],
        ),
      );
    }
  }
}

class SettingCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const SettingCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 55,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.extraLightestPrimary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lighterPrimary),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            Icon(icon, color: color ?? AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: color ?? Colors.black,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.black),
          ],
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
