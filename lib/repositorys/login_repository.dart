import 'package:billing_app/constants/api_constants.dart';
import '../models/requests/login_request.dart';
import '../models/responses/login_response.dart';
import '../services/api_services.dart';

class LoginRepository {
  final _api = ApiService();

  Future<LoginResponse> login(LoginRequest request) async {
    final response = await _api.post(
      ApiConstants.loginUrl,
      data: request.toJson(),
    );
    return LoginResponse.fromJson(response.data);
  }
}
