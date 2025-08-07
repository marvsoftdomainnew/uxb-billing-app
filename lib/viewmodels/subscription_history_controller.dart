import 'package:billing_app/repositorys/subscription_history_repo.dart';
import 'package:get/get.dart';
import '../models/responses/subscription_history_response.dart';
import '../utils/snackbar_util.dart';

class SubscriptionHistoryController extends GetxController {
  final SubscriptionHistoryRepo _repository = SubscriptionHistoryRepo(); // Rename if needed
  var isLoading = false.obs;
  var subscriptionList = <SubscriptionData>[].obs;

  Future<void> getSubscriptionHistory() async {
    try {
      isLoading.value = true;
      final response = await _repository.getSubscriptionHistory();

      if (response.status == true) {
        if (response.data != null && response.data!.isNotEmpty) {
          subscriptionList.assignAll(response.data!);
        } else {
          subscriptionList.clear();
        }
      } else {
        SnackbarUtil.showError("Error", response.message ?? "Unknown error");
      }
    } catch (e) {
      SnackbarUtil.showError("Error", "Something went wrong while fetching subscriptions.");
    } finally {
      isLoading.value = false;
    }
  }
}
