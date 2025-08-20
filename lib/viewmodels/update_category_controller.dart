import 'dart:io';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uxb/repositorys/update_category_repo.dart';
import 'package:uxb/utils/snackbar_util.dart';
import 'package:get/get.dart';


class UpdateCategoryController extends GetxController {
  final UpdateCategoryRepo _repository = UpdateCategoryRepo();
  final isLoading = false.obs;

  Future<bool> updateItemCategory({
    required String name,
    required String categoryId,
    File? imageFile,
  }) async {
    isLoading.value = true;
    try {
      final response = await _repository.updateCategory(
        name: name,
        categoryId: categoryId,
        imageFile: imageFile,
      );

      if (response.status == true) {
        Fluttertoast.showToast(msg: "Category updated");
        return true;
      } else {
        SnackbarUtil.showError("Update Failed", response.message ?? "Unknown error",);
        return false;
      }
    } catch (e) {
      SnackbarUtil.showError(
        "Error",
        "Something went wrong while updating.",
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}