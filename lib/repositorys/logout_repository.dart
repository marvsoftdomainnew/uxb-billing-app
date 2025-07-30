import 'package:billing_app/constants/api_constants.dart';
import 'package:billing_app/constants/app_keys.dart';
import '../models/responses/logout_response.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class LogoutRepository {
  final  _api = ApiService();

  Future<LogoutResponse<void>> logout() async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.get(ApiConstants.logoutUrl, token: token);
    return LogoutResponse<void>.fromJson(response.data, (_) {});
  }
}
