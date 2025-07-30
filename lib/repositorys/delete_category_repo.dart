import 'package:billing_app/models/responses/common_response.dart';
import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class DeleteCategoryRepo {
  final _api = ApiService();

  Future<CommonResponse> deleteCategory(String categoryId) async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.delete(ApiConstants.deleteCategoryUrl(categoryId), token: token);
    return CommonResponse.fromJson(response.data);
  }
}
