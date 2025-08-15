import 'package:uxb/constants/api_constants.dart';
import 'package:uxb/models/responses/find_order_response.dart';
import 'package:uxb/services/sharedpreferences_service.dart';
import '../constants/app_keys.dart';
import '../services/api_services.dart';

class FindOrderRepo {
  final _api = ApiService();

  Future<FindOrderResponse> findOrder(String orderId) async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.get(
      ApiConstants.findOrderUrl(orderId),
      token: token,
    );

    return FindOrderResponse.fromJson(response.data);
  }
}
