import 'package:billing_app/models/responses/subscription_response.dart';
import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class SubscriptionRepository {
  final _api = ApiService();

  Future<SubscriptionResponse> getSubscription() async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.get(ApiConstants.getPricingUrl, token: token);
    return SubscriptionResponse.fromJson(response.data);
  }
}