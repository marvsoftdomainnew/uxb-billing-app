import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class PickImageUtil {
  static final ImagePicker _picker = ImagePicker();

  /// Pick image from camera or gallery and compress it
  static Future<File?> pickAndCompressImage(BuildContext context) async {
    final XFile? pickedFile = await showDialog<XFile?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Upload Product Image"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a picture'),
              onTap: () async => Navigator.pop(
                context,
                await _picker.pickImage(source: ImageSource.camera),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pick from gallery'),
              onTap: () async => Navigator.pop(
                context,
                await _picker.pickImage(source: ImageSource.gallery),
              ),
            ),
          ],
        ),
      ),
    );

    if (pickedFile == null) return null;

    final file = File(pickedFile.path);
    return await _compressImage(file);
  }

  /// Compress image under 300 KB with quality fallback
  static Future<File?> _compressImage(File file) async {
    final dir = await getTemporaryDirectory();
    final targetPath = path.join(
      dir.path,
      "compressed_${DateTime.now().millisecondsSinceEpoch}.jpg",
    );

    int quality = 70;
    XFile? xResult = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: quality,
      minWidth: 800,
      minHeight: 800,
      format: CompressFormat.jpeg,
    );

    File? result = xResult != null ? File(xResult.path) : null;

    while (result != null && await result.length() > 300 * 1024 && quality > 10) {
      quality -= 10;
      xResult = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: quality,
        minWidth: 800,
        minHeight: 800,
        format: CompressFormat.jpeg,
      );
      result = xResult != null ? File(xResult.path) : null;
    }

    return result;
  }
}
