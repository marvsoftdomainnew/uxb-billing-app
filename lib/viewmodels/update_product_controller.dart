import 'dart:io';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uxb/repositorys/update_product_repo.dart';
import 'package:uxb/utils/snackbar_util.dart';
import 'package:get/get.dart';

import '../utils/helpers/item_unit_manager.dart';

class UpdateProductController extends GetxController {
  final UpdateProductRepo _repository = UpdateProductRepo();
  final isLoading = false.obs;

  Future<bool> updateProductcont( {
    required String itemId,
    required String category,
    required String name,
    required double price,
    required String unit,
    File? imageFile,
  }) async {
    isLoading.value = true;
    try {
      final response = await _repository.updateProduct(
        itemId: itemId,
        categoryId: category,
        name: name,
        price: price,
        unit: unit,
        imageFile: imageFile,
      );
      print('response.status: ${response.status} (${response.status.runtimeType})');
      print('response.message: ${response.message}');
      if (response.status == true) {
        await ItemUnitManager.addCustomUnit(unit);
        Fluttertoast.showToast(msg: "Product update successfully");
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
