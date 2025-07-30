import 'package:get/get.dart';
import '../models/responses/subscription_response.dart';
import '../repositorys/subscription_repository.dart';
import '../utils/snackbar_util.dart';

class SubscriptionController extends GetxController {
  final SubscriptionRepository _repository = SubscriptionRepository();

  var isLoading = false.obs;
  var subscriptions = <SubscriptionModel>[].obs;

  Future<void> getSubscriptionList() async {
    try {
      isLoading.value = true;
      final response = await _repository.getSubscription();
      if (response.status == true && response.data != null) {
        subscriptions.assignAll(response.data!);
      } else {
        SnackbarUtil.showError(
          "Fetch Failed",
          response.message ?? "Unknown error",
        );
      }
    } catch (e) {
      SnackbarUtil.showError(
        "Error",
        "Something went wrong while fetching subscriptions.",
      );
    } finally {
      isLoading.value = false;
    }
  }
}
