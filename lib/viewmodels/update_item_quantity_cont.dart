import 'package:billing_app/models/requests/update_item_quantity_request.dart';
import 'package:billing_app/utils/snackbar_util.dart';
import 'package:get/get.dart';
import '../repositorys/update_Item_quantity_repo.dart';

class UpdateItemQuantityCont extends GetxController {
  final UpdateItemQuantityRepo _repository = UpdateItemQuantityRepo();

  final Map<String, RxInt> quantityMap = {}; // Holds itemId -> quantity
  final Map<String, Worker> debounceWorkers = {}; // Holds itemId -> debounce Worker

  void setQuantity(String itemId, RxInt quantity) {
    // Save quantity reference
    quantityMap[itemId] = quantity;
    // Setup debounce only once
    if (!debounceWorkers.containsKey(itemId)) {
      debounceWorkers[itemId] = debounce<int>(
        quantity,
            (val) {
          if (val > 0) {
            updateItemQuantityCont(val, itemId);
          }
        },
        time: Duration(milliseconds: 500),
      );
    }
  }

  Future<void> updateItemQuantityCont(int quantity, String itemId) async {
    try {
      final response = await _repository.updateItemQuantity(
        UpdateItemQuantityRequest(quantity: quantity),
        itemId,
      );
      if (response.status != true) {
        SnackbarUtil.showError("Error", response.message ?? "Unknown error");
      }
    } catch (e) {
      SnackbarUtil.showError("Error", "Something went wrong while updating.");
    }
  }

  @override
  void onClose() {
    // Dispose all workers
    for (var worker in debounceWorkers.values) {
      worker.dispose();
    }
    super.onClose();
  }
}
