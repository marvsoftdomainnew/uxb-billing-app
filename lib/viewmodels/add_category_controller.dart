import 'dart:io';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uxb/repositorys/add_category_repo.dart';
import 'package:uxb/utils/snackbar_util.dart';
import 'package:get/get.dart';

class AddCategoryController extends GetxController {
  final AddCategoryRepo _repository = AddCategoryRepo();
  final isLoading = false.obs;

  Future<bool> addItemCategory({
    required String name,
    File? imageFile,
  }) async {
    isLoading.value = true;
    try {
      final response = await _repository.addCategory(
        name: name,
        imageFile: imageFile,
      );

      if (response.status == true ) {
       Fluttertoast.showToast(msg: "Category created.");
        return true;
      } else {
        SnackbarUtil.showError("Error", response.message ?? "Unknown error");
        return false;
      }
    } catch (e) {
      SnackbarUtil.showError("Error", "Something went wrong.");
      return false;
    }finally{
      isLoading.value = false;
    }
  }
}
