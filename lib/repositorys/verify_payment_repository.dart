import 'package:billing_app/models/requests/verify_payment_request.dart';
import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../models/responses/verify_payment_response.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class VerifyPaymentRepository {
  final _api = ApiService();

  Future<VerifyPaymentResponse> verifyPayment(VerifyPaymentRequest request, String orderId) async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.post(
      ApiConstants.verifyPaymentUrl(orderId),
      data: request.toJson(),
      token: token,
    );

    return VerifyPaymentResponse.fromJson(response.data);
  }
}
