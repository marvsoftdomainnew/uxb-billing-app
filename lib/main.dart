import 'package:billing_app/constants/app_colors.dart';
import 'package:billing_app/constants/app_keys.dart';
import 'package:billing_app/roots/routes.dart';
import 'package:billing_app/services/sharedpreferences_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'constants/app_strings.dart';

Future<void> main() async {
WidgetsFlutterBinding.ensureInitialized();

SharedPreferencesService prefsService = await SharedPreferencesService.getInstance();

// bool hasSeenOnboarding = prefsService.getBool(onboardingStatusKey) ?? false;
bool isLogged = prefsService.getBool(AppKeys.isLoggedIn) ?? false;
// print('aaakash: $hasSeenOnboarding');
// print('aaakash: $isLogged');

  runApp(MyApp(initialRoute: isLogged ? AppRoutes.dashboard : AppRoutes.login));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appName,
      theme: ThemeData.light().copyWith(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.white,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
        ),
      ),
      // darkTheme: ThemeData.dark().copyWith(
      //   primaryColor: DarkColors.primaryColor,
      //   scaffoldBackgroundColor: DarkColors.black,
      //   colorScheme: const ColorScheme.dark(
      //     primary: DarkColors.primaryColor,
      //     secondary: DarkColors.secondaryColor,
      //   ),
      //   textTheme: const TextTheme(
      //     bodyLarge: TextStyle(color: DarkColors.textBlack),
      //     bodyMedium: TextStyle(color: DarkColors.textBlack),
      //   ),
      // ),
      // themeMode: currentTheme,
      initialRoute: initialRoute,
      getPages: AppRoutes.getRoutes(),
    );
  }
}
