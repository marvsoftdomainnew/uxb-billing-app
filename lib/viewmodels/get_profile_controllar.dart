import 'package:billing_app/repositorys/get_profile_repository.dart';
import 'package:get/get.dart';
import '../constants/app_keys.dart';
import '../models/responses/get_profile_response.dart';
import '../services/sharedpreferences_service.dart';
import '../utils/snackbar_util.dart';

class GetProfileControllar extends GetxController {
  final GetProfileRepository _repository = GetProfileRepository();
  var isLoading = false.obs;
  var userProfile = Rxn<UserProfileData>();

  Future<void> getProfileData() async {
    try {
      isLoading.value = true;
      final response = await _repository.getProfile();
      if (response.status == true && response.data != null) {
        userProfile.value = response.data;
        final prefs = await SharedPreferencesService.getInstance();
        await prefs.setInt(AppKeys.isAppActiveKey, response.data!.isAppActive);
      } else {
        SnackbarUtil.showError(
          "Fetch Failed",
          response.message ?? "Unknown error",
        );
      }
    } catch (e) {
      SnackbarUtil.showError(
        "Error",
        "Something went wrong while fetching products.",
      );
    }finally{
      isLoading.value = false;
    }
  }
}