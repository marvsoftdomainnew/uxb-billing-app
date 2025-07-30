import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../roots/routes.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  final bool showMenu;
  final bool showAdd;
  final double height;
  final VoidCallback? onBack;
  final VoidCallback? onMenuTap;
  final VoidCallback? onAddTap;

  const CustomAppBar({
    Key? key,
    required this.title,
    this.showBack = false,
    this.showMenu = false,
    this.showAdd = false,
    this.height = 56,
    this.onBack,
    this.onMenuTap,
    this.onAddTap,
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
      actions: showAdd
          ? [
        Padding(
          padding: const EdgeInsets.only(right: 12.0),
          child: GestureDetector(
            onTap: onAddTap ?? () => Get.toNamed(AppRoutes.addProduct),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white24, // or any color you like
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ]
          : null,

    );
  }
}
