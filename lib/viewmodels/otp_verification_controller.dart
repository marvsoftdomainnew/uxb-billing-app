import 'package:billing_app/constants/app_keys.dart';
import 'package:billing_app/repositorys/otp_verification_repo.dart';
import 'package:billing_app/roots/routes.dart';
import 'package:get/get.dart';
import 'package:billing_app/models/requests/otp_verification_request.dart';
import 'dart:convert';
import '../services/sharedpreferences_service.dart';
import '../utils/snackbar_util.dart';

class OtpVerificationController extends GetxController {
  final OtpVerificationRepo _repository = OtpVerificationRepo();
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  // var mobileNumber = ''.obs;

  Future<void> verifyOtp({required int mobile, required int otp}) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final request = OtpVerificationRequest(mobile: mobile, otp: otp);
      final response = await _repository.verifyOtp(request);

      if (response.status == true && response.data != null) {
        final token = response.data!.token ?? '';
        final user = response.data!.user;
        // mobileNumber.value = response.data!.user?.mobile ?? "xxxxxxxxxxxx";

        // Save token and login status to SharedPreferences
        final prefs = await SharedPreferencesService.getInstance();
        await prefs.setBool(AppKeys.isLoggedIn, true);
        await prefs.setString(AppKeys.token, token);

        if (user != null) {
          final String userJson = jsonEncode(user.toJson());
          await prefs.setString(AppKeys.userData, userJson);
        }

        Get.offAllNamed(AppRoutes.dashboard);

        SnackbarUtil.showSuccess("Success", response.message ?? "OTP verified successfully");
      } else {
        SnackbarUtil.showError("Error", response.message ?? "OTP verification failed");
      }
    } catch (e) {
      errorMessage.value = "Something went wrong: $e";
      SnackbarUtil.showError("Error", errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }
}
