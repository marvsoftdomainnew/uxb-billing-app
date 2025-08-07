import 'package:billing_app/repositorys/find_order_repo.dart';
import 'package:billing_app/utils/snackbar_util.dart';
import 'package:get/get.dart';
import '../models/responses/find_order_response.dart';

class FindOrderController extends GetxController {
  final FindOrderRepo _repository = FindOrderRepo();

  var isLoading = false.obs;
  var orderData = Rxn<OrderData>();
  var productDetails = <RxMap<String, dynamic>>[].obs;

  var cgst = 0.0.obs;
  var sgst = 0.0.obs;
  var discount = 0.0.obs;
  var serviceCharge = 0.0.obs;

  var currentOrderId = ''.obs;

  Future<void> findOrderCont(String orderId) async {
    try {
      isLoading.value = true;

      final response = await _repository.findOrder(orderId);
      if (response.status == true && response.data != null) {
        orderData.value = response.data;

        // Parse all relevant values from response
        cgst.value = double.tryParse(response.data?.cgst ?? "0") ?? 0.0;
        sgst.value = double.tryParse(response.data?.sgst ?? "0") ?? 0.0;
        discount.value = double.tryParse(response.data?.discount ?? "0") ?? 0.0;
        serviceCharge.value = double.tryParse(response.data?.serviceCharge ?? "0") ?? 0.0;

        currentOrderId.value = response.data!.id ?? '';
        final orderNo = response.data!.orderNo ?? 'N/A';
        final items = response.data!.orderItems ?? [];

        productDetails.value = items.map((item) {
          final name = item.product?.name ?? "N/A";
          final image = item.product?.image ?? "N/A";
          final quantity = item.quantity ?? 0;
          final amount = double.tryParse(item.amount ?? "0") ?? 0.0;
          final total = amount * quantity;
          final itemId = item.id;

          return {
            'orderNo': orderNo,
            'name': name,
            'image': image,
            'amount': amount,
            'quantity': quantity.obs,
            'total': total.obs,
            'itemId': itemId,
          }.obs;
        }).toList();

        /// 🔍 Print detailed breakdown
        // print("🧾 Order Summary for Order ID: ${currentOrderId.value}");
        // print("Original Price: ₹${originalPrice.toStringAsFixed(2)}");
        // print("Discount (${discount.value}%): -₹${discountAmount.toStringAsFixed(2)}");
        // print("Subtotal After Discount: ₹${subtotalAfterDiscount.toStringAsFixed(2)}");
        // print("Service Charge: +₹${serviceCharge.value.toStringAsFixed(2)}");
        // print("Taxable Value: ₹${taxableValue.toStringAsFixed(2)}");
        // print("SGST (${sgst.value}%): +₹${sgstAmount.toStringAsFixed(2)}");
        // print("CGST (${cgst.value}%): +₹${cgstAmount.toStringAsFixed(2)}");
        // print("🟢 Final Amount to be Paid: ₹${finalAmount.toStringAsFixed(2)}");
      } else {
        SnackbarUtil.showError("Fetch Failed", response.message ?? "Unknown error");
      }
    } catch (e) {
      SnackbarUtil.showError("Error", "Something went wrong while fetching order.");
    } finally {
      isLoading.value = false;
    }
  }

  /// Original Price = sum of item totals
  double get originalPrice {
    return productDetails.fold(
      0.0,
          (sum, item) => sum + (item['total']?.value ?? 0.0),
    );
  }

  /// Discounted amount
  double get discountAmount => originalPrice * discount.value / 100;

  /// After Discount
  double get subtotalAfterDiscount => originalPrice - discountAmount;

  /// Add Service Charge
  double get taxableValue => subtotalAfterDiscount + serviceCharge.value;

  /// Add SGST and CGST
  double get sgstAmount => taxableValue * sgst.value / 100;
  double get cgstAmount => taxableValue * cgst.value / 100;

  /// Final Total
  double get finalAmount => taxableValue + sgstAmount + cgstAmount;

  void removeItem(String itemId) {
    productDetails.removeWhere((item) => item['itemId'] == itemId);
  }
}
