import 'package:billing_app/repositorys/logout_repository.dart';
import 'package:billing_app/roots/routes.dart';
import 'package:billing_app/utils/snackbar_util.dart';
import 'package:get/get.dart';
import '../constants/app_keys.dart';
import '../services/sharedpreferences_service.dart';

class LogoutController extends GetxController {
  final LogoutRepository _repository = LogoutRepository();

  Future<void> logoutUser() async {
    try {
      final response = await _repository.logout();

      if (response.status == true) {
        final prefs = await SharedPreferencesService.getInstance();
        await prefs.clear();
        Get.offAllNamed(AppRoutes.login);
      } else {
        SnackbarUtil.showError(
          "Logout Failed",
          response.message ?? "Unknown error",
        );
      }
    } catch (e) {
      SnackbarUtil.showError(
        "Error",
        "Something went wrong while logging out.",
      );
    }
  }
}
