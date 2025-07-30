import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../models/responses/get_order_response.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class GetOrderRepo {
  final _api = ApiService();

  Future<GetOrderResponse> getOrder() async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.get(ApiConstants.getOrderUrl, token: token);
    return GetOrderResponse.fromJson(response.data);
  }
}