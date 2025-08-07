import 'package:billing_app/models/responses/subscription_history_response.dart';

import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../models/responses/get_order_response.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class SubscriptionHistoryRepo {
  final _api = ApiService();

  Future<SubscriptionHistoryResponse> getSubscriptionHistory() async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.get(ApiConstants.subscriptionHistoryUrl, token: token);
    return SubscriptionHistoryResponse.fromJson(response.data);
  }
}