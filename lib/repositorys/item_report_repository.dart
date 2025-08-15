import 'package:uxb/models/requests/complete_order_request.dart';
import 'package:uxb/models/requests/create_order_request.dart';
import 'package:uxb/models/responses/common_response.dart';
import 'package:uxb/models/responses/create_order_response.dart';
import 'package:uxb/models/responses/item_report_response.dart';

import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class ItemReportRepository {
  final _api = ApiService();

  Future<ItemReportResponse> itemReport() async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.post(
      ApiConstants.itemReportUrl,
      token: token,
    );
    return ItemReportResponse.fromJson(response.data);
  }
}
