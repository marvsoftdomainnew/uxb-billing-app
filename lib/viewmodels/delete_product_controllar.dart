import 'package:billing_app/repositorys/delete_product_repository.dart';
import 'package:get/get.dart';
import '../utils/snackbar_util.dart';

class DeleteProductControllar extends GetxController {
  final DeleteProductRepository _repository = DeleteProductRepository();
  var isLoading = false.obs;

  Future<void> deleteProductCont(id) async {
    try {
      isLoading.value = true;
      final response = await _repository.deleteProduct(id);
      if (response.status == true) {
        SnackbarUtil.showSuccess(
          "Success",
          response.message ?? "Product deleted successfully.",
        );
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
