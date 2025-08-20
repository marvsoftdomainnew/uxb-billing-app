import 'package:fluttertoast/fluttertoast.dart';
import 'package:uxb/models/requests/create_order_request.dart';
import 'package:uxb/roots/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/requests/kot_request.dart';
import '../repositorys/create_order_repo.dart';
import '../utils/snackbar_util.dart';
import 'kot_controller.dart';

class CreateOrderController extends GetxController {
  final CreateOrderRepo _repository = CreateOrderRepo();
  final isLoading = false.obs;
  final RxString orderId = ''.obs;

  Future<void> createOrderCont({
    required BuildContext context,
    required List<Map<String, dynamic>> selectedItems,
    String? customerName,
    String? customerMobile,
    String? sgst,
    String? cgst,
    String? serviceCharge,
    String? discount,
    String? fromButton,
  }) async {
    isLoading.value = true;
    try {
      final items = selectedItems.map((item) {
        return OrderItem(
          productId: item['id'],
          quantity: item['count'],
        );
      }).toList();

      final request = CreateOrderRequest(
        customerName: customerName ?? "",
        customerMobile: customerMobile ?? "",
        sgst: sgst ?? "",
        cgst: cgst ?? "",
        serviceCharge: serviceCharge ?? "",
        discount: discount ?? "",
        items: items,
      );

      final response = await _repository.createOrder(request);

      if (response.status == true && response.data != null) {
        var orderId = response.data?.id;

        if (orderId != null && orderId.isNotEmpty) {
          if (fromButton == 'kot') {
            final kotController = Get.put(KotController());
            final kotRequest = KotRequest(isKot: true);
            final success = await kotController.kotStatusCont(kotRequest, orderId);
            if (success) {
              Fluttertoast.showToast(msg: "KOT generated successfully");
            }
          }else if (fromButton == 'BillButton') {
            Get.toNamed(AppRoutes.orderSummaryScreen, arguments: {'orderId': orderId, 'fromButton': fromButton},);
          } else {
            Get.offNamed(AppRoutes.orderSummaryScreen, arguments: {'orderId': orderId},);
          }
        } else {
          SnackbarUtil.showError(
              "Error", "Order ID is missing. Cannot proceed to summary.");
        }
      } else {
        SnackbarUtil.showError("Error", response.message);
      }
    } catch (e) {
      SnackbarUtil.showError("Error", "Something went wrong.");
    } finally {
      isLoading.value = false;
    }
  }
}
