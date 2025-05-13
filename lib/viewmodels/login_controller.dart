import 'package:billing_app/repositorys/login_repository.dart';
import 'package:billing_app/roots/routes.dart';
import 'package:billing_app/utils/snackbar_util.dart';
import 'package:get/get.dart';
import '../models/requests/login_request.dart';

class LoginController extends GetxController {
  final LoginRepository _repository = LoginRepository();

  var isLoading = false.obs;
  var otp = 0.obs;
  var errorMessage = ''.obs;

  Future<void> login(int mobile) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await _repository.login(LoginRequest(mobile: mobile));

      if (response.status == true) {
        otp.value = response.data?.otp ?? 0;
        SnackbarUtil.showSuccess(
          "Success",
          response.message ?? "OTP sent successfully",
        );
        Get.offAllNamed(AppRoutes.otpVerification, arguments: {
          'otp': otp.value,
          'mobile': mobile,
        },);
      } else {
        errorMessage.value = response.message ?? "Login failed";
        SnackbarUtil.showError("Error", errorMessage.value);
      }
    } catch (e) {
      errorMessage.value = "Something went wrong: $e";
      Get.snackbar("Error", errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }
}
