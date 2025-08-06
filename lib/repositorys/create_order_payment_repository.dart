import 'package:billing_app/models/requests/complete_order_request.dart';
import 'package:billing_app/models/requests/create_order_request.dart';
import 'package:billing_app/models/responses/common_response.dart';
import 'package:billing_app/models/responses/create_order_response.dart';

import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../models/responses/create_order_paymetn_response.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class CreateOrderPaymentRepository {
  final _api = ApiService();

  Future<CreateOrderPaymetnResponse> createOrderPayment(String subscriptionId) async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.post(
      ApiConstants.createOrderPaymentUrl(subscriptionId),
      token: token,
    );

    return CreateOrderPaymetnResponse.fromJson(response.data);
  }
}
