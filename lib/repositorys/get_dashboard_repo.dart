import 'package:billing_app/models/responses/dasboard_response.dart';

import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../models/responses/get_order_response.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class GetDashboardRepo {
  final _api = ApiService();

  Future<DasboardResponse> getDashboard() async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.get(ApiConstants.getDashboardUrl, token: token);
    return DasboardResponse.fromJson(response.data);
  }
}