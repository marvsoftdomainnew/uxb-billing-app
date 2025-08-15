import 'package:uxb/repositorys/item_report_repository.dart';
import 'package:uxb/utils/snackbar_util.dart';
import 'package:get/get.dart';

import '../models/responses/item_report_response.dart';


class ItemReportController extends GetxController {
  final ItemReportRepository _repository = ItemReportRepository();

  final isLoading = false.obs;
  final itemReport = Rx<ItemReportResponse?>(null);

  Future<void> fetchItemReport() async {
    isLoading.value = true;
    try {
      final response = await _repository.itemReport();

      if (response.status == true) {
        itemReport.value = response;
      } else {
        SnackbarUtil.showError(
          "Fetch Failed",
          response.message ?? "Unable to fetch report",
        );
      }
    } catch (e) {
      SnackbarUtil.showError(
        "Error",
        "Something went wrong while fetching the report.",
      );
    } finally {
      isLoading.value = false;
    }
  }
}
