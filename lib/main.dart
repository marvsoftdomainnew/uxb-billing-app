import 'package:billing_app/constants/app_colors.dart';
import 'package:billing_app/roots/routes.dart';
import 'package:billing_app/services/sharedpreferences_service.dart';
import 'package:billing_app/utils/thems/app_theme.dart';
import 'package:billing_app/viewmodels/app_state_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'constants/app_strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferencesService.getInstance();
  final appStateController = AppStateController(prefs);
  await appStateController.initialize();

  Get.put(appStateController);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Get.find<AppStateController>();
    return Obx(()=>GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appName,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.lightTheme,
      themeMode: appState.themeMode.value,
      initialRoute: AppRoutes.splash,
      getPages: AppRoutes.getRoutes(),
    ));
  }
}
