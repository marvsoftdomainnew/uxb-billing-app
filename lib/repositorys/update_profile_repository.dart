import 'dart:io';
import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../models/responses/update_profile_response.dart';
import '../services/api_services.dart';
import '../services/sharedpreferences_service.dart';

class UpdateProfileRepository {
  final _api = ApiService();

  Future<UpdateProfileResponse> updateProfile({
    required String name,
    required String businessName,
    required String email,
    required String gst,
    required String city,
    required String pincode,
    required String address,
    File? imageFile,
    File? logoFile,
  }) async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.token);

    final formData = FormData.fromMap({
      'name': name,
      'businessName': businessName,
      'email': email,
      'gst': gst,
      'city': city,
      'pincode': pincode,
      'address': address,
      if (imageFile != null)
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split('/').last,
        ),
      if (logoFile != null)
        'logo': await MultipartFile.fromFile(
          logoFile.path,
          filename: logoFile.path.split('/').last,
        ),
    });

    final response = await _api.post(
      ApiConstants.updateProfileUrl,
      data: formData,
      token: token,
    );

    return UpdateProfileResponse.fromJson(response.data);
  }
}



