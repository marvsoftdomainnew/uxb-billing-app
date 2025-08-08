import 'package:billing_app/models/requests/create_order_request.dart';
import 'package:billing_app/models/responses/create_order_response.dart';

import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class CreateOrderRepo {
  final _api = ApiService();

  Future<CreateOrderResponse> createOrder(CreateOrderRequest request) async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);


    final response = await _api.post(
      ApiConstants.createOrderUrl,
      data: request.toJson(),
      token: token,
    );

    return CreateOrderResponse.fromJson(response.data);
  }
}
