import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../roots/routes.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  final bool showMenu;
  final bool showIcon;
  final bool isActionLoading;
  final double height;
  final VoidCallback? onBack;
  final VoidCallback? onMenuTap;
  final IconData? actionIcon;
  final Color? actionIconColor;
  final VoidCallback? onActionTap;

  const CustomAppBar({
    Key? key,
    required this.title,
    this.showBack = false,
    this.showMenu = false,
    this.showIcon = false,
    this.isActionLoading = false,
    this.height = 56,
    this.onBack,
    this.onMenuTap,
    this.actionIcon,
    this.actionIconColor,
    this.onActionTap,
  }) : super(key: key);

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.white,
      // centerTitle: true,
      automaticallyImplyLeading: false,
      leading: showBack
          ? IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.black),
        onPressed: () {
          if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
          if (onBack != null) onBack!();
          else Get.back();
        },
      )
          : showMenu
          ? IconButton(
        icon: const Icon(Icons.menu, color: AppColors.black,size: 28,),
        onPressed: onMenuTap,
      )
          : null,
      title: Text(
        title,
        style: const TextStyle(color: AppColors.black, fontSize: 22),
      ),
      actions: showIcon
          ? [
        Padding(
          padding: const EdgeInsets.only(right: 18.0),
          child: GestureDetector(
            onTap: isActionLoading ? null : onActionTap,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: isActionLoading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor:
                  AlwaysStoppedAnimation(AppColors.black),
                ),
              )
                  : Icon(
                actionIcon,
                color: actionIconColor ?? AppColors.black,
              ),
            ),
          ),
        ),
      ]
          : null,
    );
  }
}