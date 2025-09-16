import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_keys.dart';
import '../../services/sharedpreferences_service.dart';
import '../../viewmodels/find_order_controller.dart';
import '../bluetooth_utils.dart';
import '../../models/responses/get_product_response.dart';
import '../../services/printer_service.dart';

class PrintHelper {
  static Future<void> startPrinting(
      BuildContext context,
      FindOrderController controller, {
        bool fromBillButton = false,
      }) async {
    try {
      final now = DateTime.now();
      final formattedDate =
          "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}";
      final formattedTime = TimeOfDay.fromDateTime(now).format(context);
      final orderId = controller.currentOrderId.value;

      final prefs = await SharedPreferencesService.getInstance();
      final logoPath = prefs.getString(AppKeys.logoKey);
      final shopName = prefs.getString(AppKeys.shopnameKey) ?? "My Shop";
      final address = prefs.getString(AppKeys.address) ?? "";
      final logoUrl = (logoPath != null && logoPath.isNotEmpty)
          ? '${ApiConstants.ImageBaseUrl}/$logoPath'
          : null;

      final isReady = await BluetoothUtils.preparePrinterConnection(context);
      if (!isReady) return;

      final products = controller.productDetails;

      if (fromBillButton) {
        Map<Product, int> productCounts = {
          for (var item in products)
            Product(
              id: item['itemId'],
              name: item['name'],
              price: item['amount'].toString(),
            ): item['quantity'].value,
        };

        final customerMobile = controller.orderData.value?.customerMobile ?? "N/A";

        await PrinterService.printBill(
          context,
          productCounts,
          formattedDate,
          formattedTime,
          controller,
          shopName: shopName,
          address: address,
          logoUrl: logoUrl,
          customerMobile: customerMobile,
        );
      } else {
        final customerName = controller.orderData.value?.customerName ?? "N/A";
        final customerMobile = controller.orderData.value?.customerMobile ?? "N/A";

        await PrinterService.printTextInvoice(
          context: context,
          products: products,
          orderId: orderId,
          customerName: customerName,
          customerMobile: customerMobile,
          date: formattedDate,
          time: formattedTime,
          controller: controller,
          shopName: shopName,
          address: address,
          logoUrl: logoUrl,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error during print: $e");
    }
  }
}
