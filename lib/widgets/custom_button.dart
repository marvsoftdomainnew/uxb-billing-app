import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final double height;
  final double width;
  final double radius;
  final Color backgroundColor;
  final Color textColor;
  final double textSize;
  final bool isLoading;
  final bool isDisabled;
  final FontWeight fontWeight;

  const CustomButton({
    Key? key,
    required this.text,
    required this.onTap,
    this.height = 48,
    this.width = double.infinity,
    this.radius = 10,
    this.backgroundColor = AppColors.primary,
    this.textColor = AppColors.white,
    this.textSize = 16,
    this.isLoading = false,
    this.isDisabled = false,
    this.fontWeight = FontWeight.w600,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Colors when disabled
    final disabledBackgroundColor = AppColors.lighterGrey;
    final disabledTextColor = AppColors.darkGrey;

    final effectiveBackgroundColor = isDisabled
        ? disabledBackgroundColor
        : backgroundColor;

    final effectiveTextColor = isDisabled
        ? disabledTextColor
        : textColor;

    return SizedBox(
      width: width,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: (isLoading || isDisabled) ? null : onTap,
        child: Container(
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: effectiveBackgroundColor,
            borderRadius: BorderRadius.circular(radius),
          ),
          child: isLoading
              ? const SizedBox(
            height: 28,
            width: 28,
            child: CircularProgressIndicator(
              color: AppColors.white,
              strokeWidth: 2.5,
            ),
          )
              : Text(
            text,
            style: TextStyle(
              color: effectiveTextColor,
              fontSize: textSize,
              fontWeight: fontWeight,
            ),
          ),
        ),
      ),
    );
  }
}
