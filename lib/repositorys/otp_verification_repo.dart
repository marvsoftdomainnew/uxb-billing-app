import 'package:uxb/constants/api_constants.dart';
import 'package:uxb/models/requests/otp_verification_request.dart';
import 'package:uxb/models/responses/otp_verification_response.dart';
import '../services/api_services.dart';

class OtpVerificationRepo {
  final _api = ApiService();

  Future<OtpVerificationResponse> verifyOtp(OtpVerificationRequest request) async {
    final response = await _api.post(
      ApiConstants.otpVerifyUrl,
      data: request.toJson(),
    );
    return OtpVerificationResponse.fromJson(response.data);
  }
}
