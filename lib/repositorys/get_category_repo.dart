import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../models/responses/get_category_response.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class GetCategoryRepo {
  final _api = ApiService();

  Future<GetCategoryResponse> getCategory() async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.get(ApiConstants.getCategoryUrl, token: token);
    return GetCategoryResponse.fromJson(response.data);
  }
}
