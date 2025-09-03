import 'dart:async';
import 'dart:core';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uxb/roots/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_printer/flutter_bluetooth_printer_library.dart';
import 'package:get/get.dart';
import '../models/responses/get_product_response.dart';
import '../utils/bluetooth_utils.dart';
import '../utils/logger.dart';
import '../viewmodels/find_order_controller.dart';

class PrinterService {
  static ReceiptController? _controller;

  static Future<void> printKot(
      BuildContext context,
      Map<Product, int> productCounts,
      String kotDate,
      String kotTime,
      ) async {
    final isReady = await BluetoothUtils.preparePrinterConnection(context);
    if (!isReady) return;

    await showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        child: SizedBox.expand(
          child: Receipt(
            builder: (context) => _buildKotReceipt(productCounts, kotDate, kotTime),
            onInitialized: (controller) async {
              await _handlePrintInit(controller, context, addFeeds: 5);
            },
          ),
        ),
      ),
    );
  }

  static Future<void> printBill(
      BuildContext context,
      Map<Product, int> productCounts,
      String billDate,
      String billTime,
      FindOrderController controller, {
        required String shopName,
        String? logoUrl,
        required String customerMobile,
        required String address,
      }) async {
    final isReady = await BluetoothUtils.preparePrinterConnection(context);
    if (!isReady) return;

    ImageProvider? logoImageProvider;

    // ✅ Load and assign image only once
    if (logoUrl != null) {
      final completer = Completer<void>();
      final image = NetworkImage(logoUrl);

      final stream = image.resolve(const ImageConfiguration());
      final listener = ImageStreamListener(
            (ImageInfo imageInfo, bool syncCall) {
          logoImageProvider = image; // ✅ assign correctly here
          completer.complete();
        },
        onError: (dynamic error, StackTrace? stackTrace) {
          appLog("❌ Logo image failed to load: $error");
          logoImageProvider = null;
          completer.complete(); // continue even if image fails
        },
      );

      stream.addListener(listener);
      await completer.future;
      stream.removeListener(listener);
    }

    // ✅ Pass the image provider instead of logoUrl
    await showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        child: SizedBox.expand(
          child: Receipt(
            builder: (context) => _buildBillReceipt(
              productCounts,
              billDate,
              billTime,
              controller,
              shopName,
              address,
              logoImageProvider, // ✅ use ImageProvider, not logoUrl
              customerMobile,
            ),
            onInitialized: (controller) async {
              await Future.delayed(Duration(milliseconds: 500));
              await _handlePrintInit(controller, context, addFeeds: 5);
            },
          ),
        ),
      ),
    );
  }


  static Future<void> printTextInvoice({
    required BuildContext context,
    required List<Map<String, dynamic>> products,
    required String orderId,
    required String customerName,
    required String customerMobile,
    required String date,
    required String time,
    required FindOrderController controller,
    required String shopName,
    required String address,
    String? logoUrl,
  }) async {
    final isReady = await BluetoothUtils.preparePrinterConnection(context);
    if (!isReady) return;
    ImageProvider? logoImageProvider;
    if (logoUrl != null) {
      final completer = Completer<void>();
      final image = NetworkImage(logoUrl);  // ✅ create once

      final stream = image.resolve(const ImageConfiguration());
      final listener = ImageStreamListener(
            (ImageInfo imageInfo, bool syncCall) {
          logoImageProvider = image; // ✅ assign here!
          completer.complete();
        },
        onError: (dynamic error, StackTrace? stackTrace) {
          appLog("❌ Logo image failed to load: $error");
          logoImageProvider = null; // optional, already null
          completer.complete();     // proceed even if failed
        },
      );

      stream.addListener(listener);
      await completer.future;
      stream.removeListener(listener);
    }

    // ✅ Now show dialog and render the receipt
    await showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        child: SizedBox.expand(
          child: Receipt(
            builder: (context) => _buildTextInvoiceReceipt(
              products,
              orderId,
              customerName,
              customerMobile,
              date,
              time,
              controller,
              shopName,
              address,
              logoImageProvider,
            ),
            onInitialized: (controller) async {
              await Future.delayed(Duration(milliseconds: 500));
              await _handlePrintInit(controller, context, addFeeds: 5);
            },
          ),
        ),
      ),
    );
  }


  static Future<void> _handlePrintInit(ReceiptController controller, BuildContext context, {int addFeeds = 2}) async {
    await controller.print(
      address: BluetoothUtils.printerAddress!,
      keepConnected: true,
      addFeeds: addFeeds,
    );
    Fluttertoast.showToast(msg: "Printed successfully");
    Get.offAllNamed(AppRoutes.dashboard) ;
  }

  static Widget _buildKotReceipt(Map<Product, int> productCounts, String kotDate,
      String kotTime,) {
    double total = 0.0;
    const double headerFontSize = 32;
    const double labelFontSize = 18;
    const double rowFontSize = 20;
    const double columnTitleFontSize = 22;


    final rows = <Widget>[
      Center(child: Text("KOT", style: TextStyle(fontSize:headerFontSize,fontWeight: FontWeight.bold))),
      SizedBox(height: 20),
      Row(
        children: [
          Expanded(
            flex: 1,
            child: Text('$kotDate $kotTime',style: TextStyle(fontSize: labelFontSize), textAlign: TextAlign.right,),
          ),
        ],
      ),
      SizedBox(height: 20),
      Divider(thickness: 1),
      // Row(
      //   children: [
      //     Expanded(flex: 1, child: Text('Name: ',style: TextStyle(fontSize: labelFontSize),),
      //     ),
      //   ],
      // ),
      // SizedBox(height: 5),
      // Row(
      //   children: [Expanded(flex: 1, child: Text('Table no:',style: TextStyle(fontSize: labelFontSize)),
      //     ),
      //   ],
      // ),
      // Divider(thickness: 1),
      Row(
        children: [
          Expanded(child: Text('SL', style: TextStyle(fontWeight: FontWeight.bold,fontSize: columnTitleFontSize))),
          Expanded(flex: 4, child: Text('Product', style: TextStyle(fontWeight: FontWeight.bold,fontSize: columnTitleFontSize))),
          Expanded(flex: 2, child: Text('Qty.', style: TextStyle(fontWeight: FontWeight.bold,fontSize: columnTitleFontSize), textAlign: TextAlign.right)),
        ],
      ),
      Divider(thickness: 1),
    ];

    int i = 1;
    productCounts.forEach((product, count) {
      final rate = double.tryParse(product.price ?? '0') ?? 0;
      final subtotal = rate * count;
      total += subtotal;
      rows.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Expanded( child: Text(i.toString(),style: TextStyle(fontSize: rowFontSize),)),
            Expanded(flex: 5, child: Text(product.name ?? '',style: TextStyle(fontSize: rowFontSize))),
            Expanded(flex: 1, child: Text('$count', textAlign: TextAlign.center,style: TextStyle(fontSize: rowFontSize))),
          ],
        ),
      ));
      i++;
    });

    rows.addAll([
      Divider(thickness: 1),
      SizedBox(height: 10),
      Row(
        children: [
          Expanded(
              flex: 8,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text('Total Item:',
                    style: TextStyle(fontWeight: FontWeight.bold,fontSize: columnTitleFontSize)),
              )),
          Expanded(
              flex: 2,
              child: Text('${productCounts.length}',
                  style: TextStyle(fontWeight: FontWeight.bold,fontSize: 24),
                  textAlign: TextAlign.right,)),
        ],
      ),
      SizedBox(height: 10),
    ]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows,
    );
  }

  static Widget _buildBillReceipt(Map<Product, int> productCounts, String billDate, String billTime,  FindOrderController controller, String shopName,String address,
      ImageProvider? logoImageProvider,
      String customerMobile,) {
    final orderData = controller.orderData.value!;
    final orderNo = orderData.orderNo ?? 'N/A';
    // 🔍 LOGGING START
    appLog("📦 Receipt Build Log:");
    appLog("Shop Name: $shopName");
    appLog("Address: $address");
    appLog("Logo URL: $logoImageProvider");
    appLog("Customer Mobile: $customerMobile");
    appLog("Order No: $orderNo");
    appLog("Bill Date: $billDate");
    appLog("Bill Time: $billTime");
    appLog("Product Count: ${productCounts.length}");
    productCounts.forEach((product, count) {
      appLog(" - Product: ${product.name}, Qty: $count, Rate: ${product.price}");
    });
    // 🔍 LOGGING END
    double total = 0.0;
    const double headerFontSize = 30;
    const double labelFontSize = 18;
    const double rowFontSize = 22;
    const double totalFontSize = 24;
    const double columnTitleFontSize = 22;
    String formatAmount(double value) {
      return value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
    }

    final rows = <Widget>[
      if (logoImageProvider != null)
        Center(
          child: ClipOval(
            child: Image(
              image: logoImageProvider,
              height: 210,
              width: 210,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, size: 50),
            ),
          ),
        ),
      const SizedBox(height: 20),
      Center(
        child: Text(
          shopName, style: const TextStyle( fontWeight: FontWeight.bold),
        ),
      ),
      const SizedBox(height: 10),
      Center(
        child: Text(
          address, style: const TextStyle( fontWeight: FontWeight.bold),
        ),
      ),
      const SizedBox(height: 20),
      Row(
        children: [
          Expanded(flex: 3, child: Text("No: $orderNo", style: TextStyle(fontSize: labelFontSize))),
          Expanded(
            flex: 6,
            child: Text('$billDate $billTime', style: TextStyle(fontSize: labelFontSize), textAlign: TextAlign.right),
          ),
        ],
      ),
      SizedBox(height: 10),
      Row(
        children: [
          Expanded(child: Text("Phone: $customerMobile", style: TextStyle(fontSize: 20))),
        ],
      ),
      SizedBox(height: 20),
      Divider(thickness: 1),
      Row(
        children: [
          Expanded(child: Text('SL', style: TextStyle(fontWeight: FontWeight.bold,fontSize: columnTitleFontSize))),
          Expanded(flex: 4, child: Text('Product', style: TextStyle(fontWeight: FontWeight.bold,fontSize: columnTitleFontSize))),
          Expanded(flex: 2, child: Text('Qty.', style: TextStyle(fontWeight: FontWeight.bold,fontSize: columnTitleFontSize), textAlign: TextAlign.center)),
          Expanded(flex: 2, child: Text('Rate', style: TextStyle(fontWeight: FontWeight.bold,fontSize: columnTitleFontSize), textAlign: TextAlign.right)),
          Expanded(flex: 3, child: Text('Total', style: TextStyle(fontWeight: FontWeight.bold,fontSize: columnTitleFontSize), textAlign: TextAlign.right)),
        ],
      ),
      Divider(thickness: 1),
    ];

    int i = 1;
    productCounts.forEach((product, count) {
      final rate = double.tryParse(product.price ?? '0') ?? 0;
      final subtotal = rate * count;
      total += subtotal;

      rows.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Expanded(child: Text(i.toString(), style: TextStyle(fontSize: rowFontSize))),
            Expanded(flex: 4, child: Text(product.name ?? '', style: TextStyle(fontSize: rowFontSize))),
            Expanded(flex: 2, child: Text('$count', textAlign: TextAlign.center, style: TextStyle(fontSize: rowFontSize))),
            Expanded(flex: 2, child: Text('${formatAmount(rate)}', textAlign: TextAlign.right, style: TextStyle(fontSize: rowFontSize))),
            Expanded(flex: 3, child: Text('${formatAmount(subtotal)}', textAlign: TextAlign.right, style: TextStyle(fontSize: rowFontSize))),
          ],
        ),
      ));
      i++;
    });

    rows.addAll([
      Divider(thickness: 1),
      SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            flex: 8,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text('Total:', style: TextStyle(fontWeight: FontWeight.bold,fontSize: rowFontSize)),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text('₹${formatAmount(total)}',
              style: TextStyle(fontWeight: FontWeight.bold,fontSize: totalFontSize),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
      SizedBox(height: 40),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            ' Thank you \nvisit again',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 40),
          ),
        ],
      )

    ]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows,
    );
  }

  static Widget _buildTextInvoiceReceipt(
      List<Map<String, dynamic>> products,
      String orderId,
      String customerName,
      String customerMobile,
      String date,
      String time,
      FindOrderController controller,
      String shopName,
      String address,
      ImageProvider? logoImageProvider,
      ) {
    final orderData = controller.orderData.value!;
    final orderNo = orderData.orderNo ?? 'N/A';
    appLog("📦 Receipt Build Log:");
    appLog("Shop Name: $shopName");
    appLog("Address: $address");
    appLog("Logo URL: $logoImageProvider");
    appLog("Customer Mobile: $customerMobile");
    appLog("Order No: $orderNo");
    final serviceCharge = double.tryParse(orderData.serviceCharge ?? '0') ?? 0.0;
    final discount = double.tryParse(orderData.discount ?? '0') ?? 0.0;
    final sgstPercent = double.tryParse(orderData.sgst ?? '0') ?? 0.0;
    final cgstPercent = double.tryParse(orderData.cgst ?? '0') ?? 0.0;


      const double headerFontSize = 30;
      const double labelFontSize = 18;
      const double rowFontSize = 20;
      const double columnTitleFontSize = 22;

    double originalPrice = 0.0;

    String formatAmount(double value) {
      return value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
    }

    final rows = <Widget>[
      if (logoImageProvider  != null)
        Center(
          child: ClipOval(
            child: Image(
              image: logoImageProvider,
              height: 210,
              width: 210,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
              const Icon(Icons.image_not_supported, size: 50),
            ),
          ),
        ),

      const SizedBox(height: 20),
      Center(
        child: Text(
          shopName,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
      ),
      const SizedBox(height: 10),
      Center(
        child: Text(
          address, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      const SizedBox(height: 20),
      // Header details
      Row(
        children: [
          Expanded(flex: 6, child: Text("No: $orderNo", style: TextStyle(fontSize: labelFontSize))),
          Expanded(flex: 6, child: Text("$date $time", style: TextStyle(fontSize: labelFontSize), textAlign: TextAlign.right)),
        ],
      ),
      SizedBox(height: 20),
      Row(
        children: [
          Expanded(flex: 6,child: Text("Customer: $customerName", style: TextStyle(fontSize: 20))),
          Expanded(flex: 6,child: Text("Phone: $customerMobile", style: TextStyle(fontSize: 20), textAlign: TextAlign.right)),
        ],
      ),
      SizedBox(height: 10),
      Divider(thickness: 1),

      Row(
        children: [
          Expanded(child: Text('SL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: columnTitleFontSize))),
          Expanded(flex: 4, child: Text('Product', style: TextStyle(fontWeight: FontWeight.bold, fontSize: columnTitleFontSize))),
          Expanded(flex: 2, child: Text('Qty.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: columnTitleFontSize), textAlign: TextAlign.center)),
          Expanded(flex: 2, child: Text('Rate', style: TextStyle(fontWeight: FontWeight.bold, fontSize: columnTitleFontSize), textAlign: TextAlign.right)),
          Expanded(flex: 3, child: Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: columnTitleFontSize), textAlign: TextAlign.right)),
        ],
      ),
      Divider(thickness: 1),
    ];

    int i = 1;
    for (var item in products) {
      final name = item['name'] ?? '';
      final quantity = item['quantity'] ?? 0;
      final rate = (item['amount'] is RxDouble) ? item['amount'].value : (item['amount'] ?? 0.0).toDouble();
      final total = (item['total'] is RxDouble) ? item['total'].value : (item['total'] ?? 0.0).toDouble();

      originalPrice += total;

      rows.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Expanded(child: Text(i.toString(), style: TextStyle(fontSize: rowFontSize))),
            Expanded(flex: 4, child: Text(name, style: TextStyle(fontSize: rowFontSize))),
            Expanded(flex: 2, child: Text(quantity.toString(), textAlign: TextAlign.center, style: TextStyle(fontSize: rowFontSize))),
            Expanded(flex: 2, child: Text('${formatAmount(rate)}', textAlign: TextAlign.right, style: TextStyle(fontSize: rowFontSize))),
            Expanded(flex: 3, child: Text('${formatAmount(total)}', textAlign: TextAlign.right, style: TextStyle(fontSize: rowFontSize))),
          ],
        ),
      ));
      i++;
    }

    // Final calculations (matching controller logic)
    final double discountAmount = originalPrice * discount / 100;
    final double subtotalAfterDiscount = originalPrice - discountAmount;
    final double taxableValue = subtotalAfterDiscount + serviceCharge;
    final double sgstAmount = taxableValue * sgstPercent / 100;
    final double cgstAmount = taxableValue * cgstPercent / 100;
    final double finalAmount = taxableValue + sgstAmount + cgstAmount;

    // Debug log (optional)
    appLog("🧾 Order Summary for Order ID: $orderId");
    appLog("Original Price: ₹${formatAmount(originalPrice)}");
    appLog("Discount (${discount.toStringAsFixed(1)}%): -₹${formatAmount(discountAmount)}");
    appLog("Subtotal After Discount: ₹${formatAmount(subtotalAfterDiscount)}");
    appLog("Service Charge: +₹${formatAmount(serviceCharge)}");
    appLog("Taxable Value: ₹${formatAmount(taxableValue)}");
    appLog("SGST (${sgstPercent.toStringAsFixed(1)}%): +₹${formatAmount(sgstAmount)}");
    appLog("CGST (${cgstPercent.toStringAsFixed(1)}%): +₹${formatAmount(cgstAmount)}");
    appLog("🟢 Final Amount to be Paid: ₹${formatAmount(finalAmount)}");

    rows.addAll([
      SizedBox(height: 10),
      Divider(thickness: 1),
      _buildAmountRow("Sub Total", originalPrice, color: Colors.black, isBold: true),
      SizedBox(height: 10),

      // _buildAmountRow("Subtotal After Discount", subtotalAfterDiscount),
      _buildAmountRow("Service Charge", serviceCharge),
      // _buildAmountRow("Taxable Value", taxableValue),
      // _buildAmountRow("SGST @${sgstPercent.toStringAsFixed(0)}%", sgstAmount),
      // _buildAmountRow("CGST @${cgstPercent.toStringAsFixed(0)}%", cgstAmount),
      _buildAmountRow("Discount @${discount.toStringAsFixed(0)}%", -discountAmount),
      Divider(thickness: 1),
      _buildAmountRow("Total", finalAmount, isBold: true, color: Colors.green[800]),
      SizedBox(height: 40),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            ' Thank you \nvisit again',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 40),
          ),
        ],
      )
    ]);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
  }

  static Widget _buildAmountRow(String label, double amount, {bool isBold = false, Color? color}) {
    return Row(
      children: [
        Expanded(flex: 8, child: Text(label, style: TextStyle(fontSize: 20, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color))),
        Expanded(flex: 5, child: Text(
          amount >= 0 ? '₹${amount.toStringAsFixed(2)}' : '- ₹${amount.abs().toStringAsFixed(2)}',
          textAlign: TextAlign.right,
          style: TextStyle(fontSize: 24, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color),
        )),
      ],
    );
  }


}


