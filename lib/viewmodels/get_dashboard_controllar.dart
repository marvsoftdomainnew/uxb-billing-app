import 'package:get/get.dart';
import '../repositorys/get_dashboard_repo.dart';
import '../utils/snackbar_util.dart';

class GetDashboardControllar extends GetxController {
  final GetDashboardRepo _repository = GetDashboardRepo();

  var isLoading = false.obs;

  var orderCount = 0.obs;
  var saleToday = 0.0.obs;
  var cash = 0.0.obs;
  var upi = 0.0.obs;
  var card = 0.0.obs;
  var kot = 0.obs;

  Future<void> getDashboardCont() async {
    try {
      isLoading.value = true;

      final response = await _repository.getDashboard();

      if (response.status == true && response.data != null) {
        final data = response.data!;
        orderCount.value = data.order ?? 0;
        saleToday.value = (data.saleToday ?? 0).toDouble();
        cash.value = (data.cash ?? 0).toDouble();
        upi.value = (data.upi ?? 0).toDouble();
        card.value = (data.card ?? 0).toDouble();

        // Only set kot if it's present (defensive coding)
        if (data.kot != null) {
          kot.value = data.kot!;
        }
      } else {
        SnackbarUtil.showError("Error", response.message ?? "Unknown error");
      }
    } catch (e) {
      SnackbarUtil.showError("Error", "Something went wrong while fetching dashboard.");
    } finally {
      isLoading.value = false;
    }
  }
}
