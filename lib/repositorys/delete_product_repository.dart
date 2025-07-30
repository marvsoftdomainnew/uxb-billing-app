import 'package:billing_app/models/responses/common_response.dart';
import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class DeleteProductRepository {
  final _api = ApiService();

  Future<CommonResponse> deleteProduct(String productId) async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.delete(ApiConstants.deleteProductUrl(productId), token: token);
    return CommonResponse.fromJson(response.data);
  }
}
