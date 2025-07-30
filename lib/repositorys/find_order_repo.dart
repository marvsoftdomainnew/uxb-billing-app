import 'package:billing_app/constants/api_constants.dart';
import 'package:billing_app/models/responses/find_order_response.dart';
import 'package:billing_app/services/sharedpreferences_service.dart';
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
