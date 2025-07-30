import 'package:get/get.dart';
import '../models/responses/get_product_response.dart';
import '../repositorys/get_product_repo.dart';
import '../utils/snackbar_util.dart';

class GetProductController extends GetxController {
  final GetProductRepo _repository = GetProductRepo();
  var isLoading = false.obs;
  var productList = <Product>[].obs;

  Future<void> getProductList() async {
    try {
      isLoading.value = true;
      final response = await _repository.getProduct();
      if (response.status == true) {
        if (response.data != null && response.data!.isNotEmpty) {
          productList.value = response.data!;
        } else {
          productList.clear();
        }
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
