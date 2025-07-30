// import 'package:flutter/material.dart';
// import '../../Constants/app_colors.dart';
//
// class AppTheme {
//   static ThemeData lightTheme = ThemeData.light().copyWith(
//     primaryColor: AppColors.primary,
//     scaffoldBackgroundColor: AppColors.white,
//     colorScheme: const ColorScheme.light(
//       primary: AppColors.primary,
//       secondary: AppColors.secondary,
//     ),
//     textTheme: ThemeData.light().textTheme.apply(
//       fontFamily: 'Poppins',
//       bodyColor: AppColors.lightText,
//       displayColor: AppColors.lightText,
//     ),
//     appBarTheme: const AppBarTheme(
//       backgroundColor: AppColors.primary,
//       foregroundColor: Colors.white,
//     ),
//   );
//
//   static ThemeData darkTheme = ThemeData.dark().copyWith(
//     primaryColor: AppColors.primary,
//     scaffoldBackgroundColor: AppColors.darkBackground,
//     colorScheme: const ColorScheme.dark(
//       primary: AppColors.primary,
//       secondary: AppColors.secondary,
//     ),
//     textTheme: ThemeData.dark().textTheme.apply(
//       fontFamily: 'Poppins',
//       bodyColor: AppColors.darkText,
//       displayColor: AppColors.darkText,
//     ),
//     appBarTheme: const AppBarTheme(
//       backgroundColor: AppColors.primary,
//       foregroundColor: Colors.white,
//     ),
//   );
// }
import 'package:flutter/material.dart';
import '../../Constants/app_colors.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData.light().copyWith(
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.white,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      background: AppColors.lightBackground,
      error: AppColors.errorRed,
    ),
    textTheme: ThemeData.light().textTheme.apply(
      fontFamily: 'Poppins',
      bodyColor: AppColors.lightText,
      displayColor: AppColors.lightText,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      elevation: 0,
    ),
    iconTheme: const IconThemeData(color: AppColors.iconGrey),
    dividerColor: AppColors.borderGrey,
  );

  static ThemeData darkTheme = ThemeData.dark().copyWith(
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.darkBackground,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      background: AppColors.darkBackground,
      error: AppColors.errorRed,
    ),
    textTheme: ThemeData.dark().textTheme.apply(
      fontFamily: 'Poppins',
      bodyColor: AppColors.darkText,
      displayColor: AppColors.darkText,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      elevation: 0,
    ),
    iconTheme: const IconThemeData(color: AppColors.white),
    dividerColor: AppColors.darkGrey,
  );
}
