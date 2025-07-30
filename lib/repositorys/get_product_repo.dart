import 'package:billing_app/models/responses/get_product_response.dart';
import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class GetProductRepo {
  final _api = ApiService();

  Future<GetProductResponse> getProduct() async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.get(ApiConstants.getProductUrl, token: token);
    return GetProductResponse.fromJson(response.data);
  }
}
