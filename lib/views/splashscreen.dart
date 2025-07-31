import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:billing_app/constants/app_keys.dart';
import 'package:billing_app/services/sharedpreferences_service.dart';
import '../roots/routes.dart';

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();
    _initialize();
  }

  Future<void> _initialize() async {
    final prefs = await SharedPreferencesService.getInstance();

    bool isLogged = prefs.getBool(AppKeys.isLogin) ?? false;
    bool isProfileCompleted = prefs.getBool(AppKeys.isProfile) ?? false;

    await Future.delayed(const Duration(seconds: 3));

    if (!isLogged) {
      Get.offAllNamed(AppRoutes.login);
    } else if (!isProfileCompleted) {
      Get.offAllNamed(AppRoutes.completeProfile);
    } else {
      Get.offAllNamed(AppRoutes.dashboard);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final imageSize = screenWidth * 0.45; // 45% of screen width

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(imageSize * 0.25), // proportional border radius
              child: Image.asset(
                'lib/assets/images/logo.png',
                height: imageSize,
                width: imageSize,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );
  }

}

