import 'package:uxb/constants/api_constants.dart';
import 'package:uxb/models/requests/add_category_request.dart';
import 'package:uxb/models/requests/update_item_quantity_request.dart';
import 'package:uxb/models/responses/add_category_response.dart';
import 'package:uxb/models/responses/update_item_quntity_response.dart';
import 'package:uxb/services/sharedpreferences_service.dart';
import '../constants/app_keys.dart';
import '../services/api_services.dart';

class UpdateItemQuantityRepo {
  final _api = ApiService();

  Future<UpdateItemQuntityResponse> updateItemQuantity(UpdateItemQuantityRequest request, String itemId) async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final response = await _api.post(
        ApiConstants.updateQuantityUrl(itemId),
        data: request.toJson(),
        token: token
    );
    return UpdateItemQuntityResponse.fromJson(response.data);
  }
}
