import 'package:billing_app/repositorys/get_category_repo.dart';
import 'package:billing_app/utils/snackbar_util.dart';
import 'package:get/get.dart';

import '../models/responses/get_category_response.dart';

class GetCategoryController extends GetxController {
  final GetCategoryRepo _repository = GetCategoryRepo();
  var isLoading = false.obs;
  var categoryList = <CategoryModel>[].obs;

  Future<void> getItemCategory() async {
    try {
      isLoading.value = true;
      final response = await _repository.getCategory();
      if (response.status == true) {
        if(response.data != null &&
            response.data!.isNotEmpty){
          categoryList.value = response.data!;
        }
      } else {
        SnackbarUtil.showError(
          "Error",
          response.message ?? "Unknown error",
        );
      }
    } catch (e) {
      SnackbarUtil.showError(
        "Error",
        "Something went wrong while logging out.",
      );
    }finally{
      isLoading.value = false;
    }
  }
}
