import 'dart:io';
import 'package:dio/dio.dart';
import 'package:billing_app/constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../models/responses/add_product_response.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class AddProductRepo {
  final _api = ApiService();

  Future<AddProductResponse> addProduct({
    required String categoryId,
    required String name,
    required int price,
    required String unit,
    File? imageFile,
  }) async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final formData = FormData.fromMap({
      'category': categoryId,
      'name': name,
      'price': price,
      'unit': unit,
      if (imageFile != null)
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split('/').last,
        ),
    });

    final response = await _api.post(
      ApiConstants.addProductUrl,
      data: formData,
      token: token,
    );

    return AddProductResponse.fromJson(response.data);
  }
}
