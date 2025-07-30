import 'package:billing_app/models/responses/get_product_response.dart';
import 'package:billing_app/models/responses/get_profile_response.dart';
import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class GetProfileRepository {
  final _api = ApiService();

  Future<GetProfileResponse> getProfile() async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.get(ApiConstants.getProfileUrl, token: token);
    return GetProfileResponse.fromJson(response.data);
  }
}
