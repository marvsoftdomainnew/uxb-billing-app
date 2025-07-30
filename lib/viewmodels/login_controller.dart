import 'package:billing_app/repositorys/login_repository.dart';
import 'package:billing_app/roots/routes.dart';
import 'package:billing_app/utils/snackbar_util.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../models/requests/login_request.dart';

class LoginController extends GetxController {
  final LoginRepository _repository = LoginRepository();

  final isLoading = false.obs;
  final errorText = RxnString(); // Align with your UI naming

  /// Validates phone and terms agreement.
  /// Returns error message if invalid, else null.
  String? validatePhone(String phone, bool agreed) {
    if (phone.isEmpty) {
      return "Please enter phone number";
    } else if (phone.length != 10 || !RegExp(r'^[0-9]+$').hasMatch(phone)) {
      return "Enter a valid 10-digit number";
    } else if (!agreed) {
      return "You must agree to the terms and conditions";
    }
    return null;
  }

  /// Handles login API call, error extraction, and navigation.
  Future<void> login(
      int mobile, {
        bool navigateToOtp = true,
      }) async {
    isLoading.value = true;
    errorText.value = null;

    try {
      final response = await _repository.login(LoginRequest(mobile: mobile));

      if (response.status == true) {
        SnackbarUtil.showSuccess(
          "Success",
          response.message ?? "OTP sent successfully",
        );
        if (navigateToOtp) {
          Get.toNamed(
            AppRoutes.otpVerification,
            arguments: {'mobile': mobile},
          );
        }
      } else {
        // Prefer specific field error if available
        final message = response.errors?['mobile'] ??
            response.message ??
            "Login failed";
        errorText.value = message;
        SnackbarUtil.showError("Error", message);
      }
    } catch (e) {
      String message = "Unexpected error occurred";
      if (e is DioException) {
        final responseData = e.response?.data;
        if (responseData != null) {
          message = responseData['errors']?['mobile'] ??
              responseData['message'] ??
              e.message ??
              message;
        } else {
          message = e.message ?? message;
        }
      } else {
        message = "Unexpected error: $e";
      }
      errorText.value = message;
      SnackbarUtil.showError("Error", message);
    } finally {
      isLoading.value = false;
    }
  }
}
