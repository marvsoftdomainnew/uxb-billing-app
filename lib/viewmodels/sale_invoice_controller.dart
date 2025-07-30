import 'package:get/get.dart';
import '../models/responses/get_product_response.dart';

class SaleInvoiceController extends GetxController {
  var productCounts = <Product, int>{}.obs;
  var totalPrice = 0.0.obs;

  void updateProductCount(Product product, double priceValue) {
    final unitPrice = double.tryParse(product.price ?? '0') ?? 0;
    final count = (unitPrice == 0) ? 0 : (priceValue / unitPrice).round();

    if (count == 0) {
      productCounts.remove(product);
    } else {
      productCounts[product] = count;
    }

    updateTotal();
  }

  void updateTotal() {
    double newTotal = 0.0;
    for (var entry in productCounts.entries) {
      final price = double.tryParse(entry.key.price ?? '0') ?? 0;
      newTotal += entry.value * price;
    }
    totalPrice.value = newTotal;
  }
}
