import 'dart:convert';
import 'dart:io';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uxb/repositorys/update_profile_repository.dart';
import 'package:uxb/utils/snackbar_util.dart';
import 'package:get/get.dart';
import '../constants/app_keys.dart';
import '../roots/routes.dart';
import '../services/sharedpreferences_service.dart';

class UpdateProfileController extends GetxController {
  final UpdateProfileRepository _repository = UpdateProfileRepository();
  final isLoading = false.obs;

  Future<bool> updateProfile({
    required String name,
    required String businessName,
    required String email,
    required String gst,
    required String city,
    required String pincode,
    required String address,
    File? imageFile,
    File? logoFile,
    bool fromEditProfile = false,
  }) async {
    isLoading.value = true;
    try {
      final response = await _repository.updateProfile(
        name: name,
        businessName: businessName,
        email: email,
        gst: gst,
        city: city,
        pincode: pincode,
        address: address,
        imageFile: imageFile,
        logoFile: logoFile,
      );

      if (response.status == true) {
        final data = response.data!;
        final prefs = await SharedPreferencesService.getInstance();
        await prefs.setBool(AppKeys.isProfile, true);
        Fluttertoast.showToast(msg: "Profile updated successfully");
        if (fromEditProfile) {
          final String userJson = jsonEncode(data.toJson());
          await prefs.setString(AppKeys.userData, userJson);
          await prefs.setString(AppKeys.logoKey, data.logo ?? "");
          await prefs.setString(AppKeys.shopnameKey, data.businessName ?? "");
          await prefs.setString(AppKeys.address, data.address ?? "");
          return true;
        } else {
          print("📦 Rkldsjfkl sdogjskl:");
          final String userJson = jsonEncode(data.toJson());
          await prefs.setString(AppKeys.userData, userJson);
          await prefs.setString(AppKeys.logoKey, data.logo ?? "");
          await prefs.setString(AppKeys.shopnameKey, data.businessName ?? "");
          await prefs.setString(AppKeys.address, data.address ?? "");
          Get.offAllNamed(AppRoutes.dashboard);
          return false;
        }

      } else {
        SnackbarUtil.showError("Update Failed", response.message ?? "Unknown error");
        return false;
      }
    } catch (e) {
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
