import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

// class CustomFloatingButton extends StatelessWidget {
//   final String label;
//   final double iconSize;
//   final double textSize;
//   final VoidCallback onTap;
//
//   const CustomFloatingButton({
//     super.key,
//     required this.label,
//     this.iconSize = 20,
//     this.textSize = 14,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: Colors.transparent,
//       elevation: 8,
//       borderRadius: BorderRadius.circular(100),
//       shadowColor: AppColors.lightestPrimary.withOpacity(0.4),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(100),
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
//           decoration: BoxDecoration(
//             color: AppColors.primary,
//             borderRadius: BorderRadius.circular(100),
//             boxShadow: [
//               BoxShadow(
//                 color: AppColors.black.withOpacity(0.3),
//                 blurRadius: 4,
//                 spreadRadius: 1,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(Icons.add, color: AppColors.white, size: iconSize),
//               const SizedBox(width: 8),
//               Text(
//                 label,
//                 style: TextStyle(
//                   fontSize: textSize,
//                   color: AppColors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
class CustomFloatingButton extends StatelessWidget {
  final String label;
  final double iconSize;
  final double textSize;
  final EdgeInsets? padding;
  final VoidCallback onTap;

  const CustomFloatingButton({
    super.key,
    required this.label,
    this.iconSize = 20,
    this.textSize = 14,
    this.padding,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      elevation: 8,
      borderRadius: BorderRadius.circular(100),
      shadowColor: AppColors.lightestPrimary.withOpacity(0.4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(100),
        child: Container(
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(100),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withOpacity(0.3),
                blurRadius: 4,
                spreadRadius: 1,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add, color: AppColors.white, size: iconSize),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: textSize,
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
