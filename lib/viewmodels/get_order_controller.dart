import 'package:billing_app/repositorys/get_order_repo.dart';
import 'package:billing_app/utils/snackbar_util.dart';
import 'package:get/get.dart';
import '../../models/responses/get_order_response.dart';

class GetOrderController extends GetxController {
  final GetOrderRepo _repository = GetOrderRepo();
  var isLoading = false.obs;
  var orderList = <OrderData>[].obs;

  /// Original method - used in other parts of the app (no changes)
  Future<void> getOrders() async {
    try {
      isLoading.value = true;
      final response = await _repository.getOrder();

      if (response.status == true) {
        if (response.data != null && response.data!.isNotEmpty) {
          orderList.assignAll(response.data!);
        } else {
          orderList.clear();
        }
      } else {
        SnackbarUtil.showError("Error", response.message ?? "Unknown error");
      }
    } catch (e) {
      SnackbarUtil.showError("Error", "Something went wrong while fetching orders.");
    } finally {
      isLoading.value = false;
    }
  }

  ///  Derived properties
  double get cashIn => orderList
      .where((order) =>
  order.status.toLowerCase() == 'completed' &&
      order.paymentMode.toLowerCase() == 'cash')
      .fold(0.0, (sum, order) => sum + (double.tryParse(order.amount) ?? 0.0));

  double get cashOut => 0.0;

  double get netCash => cashIn - cashOut;
}
