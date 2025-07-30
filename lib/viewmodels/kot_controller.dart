import 'package:billing_app/models/requests/complete_order_request.dart';
import 'package:billing_app/models/requests/kot_request.dart';
import 'package:billing_app/repositorys/complete_order_repository.dart';
import 'package:billing_app/repositorys/kot_repository.dart';
import 'package:billing_app/utils/snackbar_util.dart';
import 'package:get/get.dart';

class KotController extends GetxController {
  final KotRepository _repository = KotRepository();
  final isLoading = false.obs;


  Future<bool> kotStatusCont(KotRequest request, String orderId) async {
    isLoading.value = true;
    try {
      final response = await _repository.kotStatus(request, orderId);
      if (response.status == true) {
        return true;
      } else {
        SnackbarUtil.showError(
          "Failed",
          response.message ?? "Unknown error",
        );
        return false;
      }
    } catch (e) {
      SnackbarUtil.showError(
        "Error",
        "Something went wrong while generating KOT.",
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

}
