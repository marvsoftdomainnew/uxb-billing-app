import 'dart:io';
import 'package:billing_app/constants/api_constants.dart';
import 'package:billing_app/models/responses/update_category_response.dart';
import 'package:billing_app/services/sharedpreferences_service.dart';
import 'package:dio/dio.dart';
import '../constants/app_keys.dart';
import '../services/api_services.dart';


class UpdateCategoryRepo {
  final _api = ApiService();

  Future<UpdateCategoryResponse> updateCategory({
    required String name,
    required String categoryId,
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
      ApiConstants.updateCategoryUrl(categoryId),
      data: formData,
      token: token,
    );

    return UpdateCategoryResponse.fromJson(response.data);
  }
  }