import 'dart:io';
import 'package:billing_app/utils/snackbar_util.dart';
import 'package:get/get.dart';
import '../repositorys/add_product_repo.dart';
import '../utils/helpers/item_unit_manager.dart';

class AddProductController extends GetxController {
  final AddProductRepo _repository = AddProductRepo();
  final isLoading = false.obs;

  Future<bool> addItemProduct({
    required String category,
    required String name,
    required int price,
    required String unit,
    File? imageFile,
  }) async {
    isLoading.value = true;
    try {
      final response = await _repository.addProduct(
        categoryId: category,
        name: name,
        price: price,
        unit: unit,
        imageFile: imageFile,
      );
      if (response.status == true) {
        await ItemUnitManager.addCustomUnit(unit);
        SnackbarUtil.showSuccess("Success", response.message ?? "Product created successfully",
        );
        return true;
      } else {
        SnackbarUtil.showError("Error", response.message ?? "Unknown error");
        return false;
      }
    } catch (e) {
      SnackbarUtil.showError("Error", "Something went wrong.");
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
