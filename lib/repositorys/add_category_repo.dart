import 'dart:io';
import 'package:billing_app/constants/api_constants.dart';
import 'package:billing_app/models/responses/add_category_response.dart';
import 'package:billing_app/services/sharedpreferences_service.dart';
import 'package:dio/dio.dart';
import '../constants/app_keys.dart';
import '../services/api_services.dart';

class AddCategoryRepo {
  final _api = ApiService();

  Future<AddCategoryResponse> addCategory({
    required String name,
    File? imageFile,
  }) async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final formData = FormData.fromMap({
      'name': name,
      if (imageFile != null)
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split('/').last,
        ),
    });

    final response = await _api.post(
      ApiConstants.addCategoryUrl,
      data: formData,
      token: token,
    );

    return AddCategoryResponse.fromJson(response.data);
  }
}
