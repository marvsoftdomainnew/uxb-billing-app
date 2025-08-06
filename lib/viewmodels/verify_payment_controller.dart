import 'package:get/get.dart';
import 'package:billing_app/models/requests/verify_payment_request.dart';
import 'package:billing_app/models/responses/verify_payment_response.dart';
import 'package:billing_app/repositorys/verify_payment_repository.dart';
import 'package:billing_app/utils/snackbar_util.dart';

class VerifyPaymentController extends GetxController {
  final isLoading = false.obs;
  final VerifyPaymentRepository _repository = VerifyPaymentRepository();

  Future<bool> verifyPaymentCont(VerifyPaymentRequest request, String orderId) async {
    isLoading.value = true;
    try {
      final VerifyPaymentResponse response = await _repository.verifyPayment(request, orderId);

      if (response.status == true) {
        return true;
      } else {
        SnackbarUtil.showError(
          "Verification Failed",
          response.message ?? "Something went wrong while verifying payment.",
        );
        return false;
      }
    } catch (e) {
      SnackbarUtil.showError(
        "Error",
        "Something went wrong while communicating with the server.",
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
