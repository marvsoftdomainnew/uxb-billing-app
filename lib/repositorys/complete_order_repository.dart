import 'package:billing_app/models/requests/complete_order_request.dart';
import 'package:billing_app/models/requests/create_order_request.dart';
import 'package:billing_app/models/responses/common_response.dart';
import 'package:billing_app/models/responses/create_order_response.dart';

import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class CompleteOrderRepository {
  final _api = ApiService();

  Future<CommonResponse> completeOrder(CompleteOrderRequest request,String orderId) async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.post(
      ApiConstants.CompleteOrderUrl(orderId),
      data: request.toJson(),
      token: token,
    );

    return CommonResponse.fromJson(response.data);
  }
}
