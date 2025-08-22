import 'dart:io';
import 'package:uxb/utils/helpers/pick_image_util.dart';
import 'package:flutter/material.dart';
import '../constants/api_constants.dart';
import '../constants/app_colors.dart';

class CustomImagePicker extends StatelessWidget {
  final File? localImageFile;
  final String? networkImagePath;
  final double height;
  final void Function(File file) onImagePicked;
  final String label;
  final double? imageSize;
  final double? fontLabelSize;
  final double? fontTextSize;

  const CustomImagePicker({
    super.key,
    required this.localImageFile,
    required this.onImagePicked,
    this.networkImagePath,
    this.height = 130,
    required this.label,
    this.imageSize,
    this.fontLabelSize,
    this.fontTextSize
  });

  @override
  Widget build(BuildContext context) {

    return GestureDetector(
      onTap: () async {
        final file = await PickImageUtil.pickAndCompressImage(context);
        if (file != null) onImagePicked(file);
      },
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.lightGrey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: _buildImagePreview(),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    if (localImageFile != null) {
      return Image.file(
        localImageFile!,
        fit: BoxFit.cover,
        width: double.infinity,
      );
    } else if (networkImagePath != null && networkImagePath!.isNotEmpty) {
      return Image.network(
        '${ApiConstants.ImageBaseUrl}/$networkImagePath',
        fit: BoxFit.cover,
        width: double.infinity,
      );
    } else {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_upload, color: AppColors.primary, size:  imageSize ?? 28 ),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(color: AppColors.primary,fontSize: fontLabelSize ?? 12)),
            const SizedBox(height: 4),
             Text("Please avoid uploading images larger than 2MB",
               style: TextStyle(fontSize: fontTextSize ?? 10,),
               textAlign: TextAlign.center,),
          ],
        ),
      );
    }
  }
}
