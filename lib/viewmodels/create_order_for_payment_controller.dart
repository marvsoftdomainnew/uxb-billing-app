
import 'package:billing_app/repositorys/create_order_payment_repository.dart';
import 'package:billing_app/utils/snackbar_util.dart';
import 'package:get/get.dart';

import '../models/responses/create_order_paymetn_response.dart';

class CreateOrderForPaymentController extends GetxController {
  final isLoading = false.obs;
  final orderId = RxnString(); // observable orderId

  final CreateOrderPaymentRepository _repository = CreateOrderPaymentRepository();

  Future<OrderData?> createOrderPaymentCont(String subscriptionId) async {
    isLoading.value = true;
    try {
      final CreateOrderPaymetnResponse response = await _repository.createOrderPayment(subscriptionId);

      if (response.status == true && response.data != null) {
        orderId.value = response.data!.id;
        return response.data;
      } else {
        SnackbarUtil.showError(
          "Order Creation Failed",
          response.message ?? "Something went wrong while creating the order.",
        );
        return null;
      }
    } catch (e) {
      SnackbarUtil.showError(
        "Error",
        "Something went wrong while communicating with the server.",
      );
      return null;
    } finally {
      isLoading.value = false;
    }
  }
}

