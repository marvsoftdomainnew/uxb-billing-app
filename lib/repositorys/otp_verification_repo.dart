import 'package:billing_app/constants/api_constants.dart';
import 'package:billing_app/models/requests/otp_verification_request.dart';
import 'package:billing_app/models/responses/otp_verification_response.dart';
import '../models/requests/login_request.dart';
import '../models/responses/login_response.dart';
import '../services/api_services.dart';

class OtpVerificationRepo {
  final _api = ApiService();

  Future<OtpVerificationResponse> verifyOtp(OtpVerificationRequest request) async {
    final response = await _api.post(
      ApiConstants.loginUrl,
      data: request.toJson(),
    );
    return OtpVerificationResponse.fromJson(response.data);
  }
}
