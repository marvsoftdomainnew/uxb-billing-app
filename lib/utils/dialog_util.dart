import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class DialogUtil {
  /// Generic reusable confirmation dialog
  static Future<bool?> showConfirmDialog(
      BuildContext context, {
        required String title,
        required String content,
        required String cancelText ,
        required String confirmText ,
        required Color confirmColor,
      }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
              const SizedBox(width: 8),
              Text(title),
            ],
          ),
          content: Text(content,style: TextStyle(fontSize: 14, color: AppColors.hintTextGrey),),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                cancelText,
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: confirmColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                confirmText,
                style: const TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }}

