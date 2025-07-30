import 'package:billing_app/models/requests/complete_order_request.dart';
import 'package:billing_app/repositorys/complete_order_repository.dart';
import 'package:billing_app/utils/snackbar_util.dart';
import 'package:get/get.dart';

class CompleteOrderControllar extends GetxController {

  final isLoading = false.obs;

  final CompleteOrderRepository _repository = CompleteOrderRepository();
  Future<bool> completeOrderCont(String paymentMode, String orderId) async {
    isLoading.value = true;
    try {
      final response = await _repository.completeOrder(CompleteOrderRequest(paymentMode: paymentMode), orderId);
      if (response.status == true) {
        return true;
      } else {
        SnackbarUtil.showError(
          "Update Failed",
          response.message ?? "Unknown error",
        );
        return false;
      }
    } catch (e) {
      SnackbarUtil.showError(
        "Error",
        "Something went wrong while logging out.",
      );
      return false;
    }finally{
      isLoading.value = false;
    }
  }
}
