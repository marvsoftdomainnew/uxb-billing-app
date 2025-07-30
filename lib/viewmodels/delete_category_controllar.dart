import 'package:billing_app/repositorys/delete_category_repo.dart';
import 'package:get/get.dart';
import '../utils/snackbar_util.dart';

class DeleteCategoryControllar extends GetxController {
  final DeleteCategoryRepo _repository = DeleteCategoryRepo();
  var isLoading = false.obs;

  Future<void> deleteCategoryCont(id) async {
    try {
      isLoading.value = true;
      final response = await _repository.deleteCategory(id);
      if (response.status == true) {
      } else {
        SnackbarUtil.showError(
          "error",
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
