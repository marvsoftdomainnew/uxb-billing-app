import 'package:billing_app/utils/dialog_util.dart';
import 'package:billing_app/viewmodels/complete_order_controllar.dart';
import 'package:billing_app/viewmodels/find_order_controller.dart';
import 'package:billing_app/views/order/widgets/OrderProductCard.dart';
import 'package:billing_app/widgets/custom_appBar.dart';
import 'package:billing_app/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_keys.dart';
import '../../models/responses/get_product_response.dart';
import '../../services/sharedpreferences_service.dart';
import '../../utils/bluetooth_utils.dart';
import '../../viewmodels/payment_method_controller.dart';
import '../../services/printer_service.dart';

class OrderSummaryScreen extends StatefulWidget {
  const OrderSummaryScreen({super.key});

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  final FlutterTts flutterTts = FlutterTts();

  final FindOrderController _findOrderController = Get.put(FindOrderController());
  final CompleteOrderControllar _completeOrderControllar = Get.put(CompleteOrderControllar());
  final PaymentMethodController _paymentMethodController = Get.put(PaymentMethodController());
  late final bool fromBillButton;
  int? _isAppActive;
  bool _isPrinting = false;
  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    String orderId = args['orderId'];
    fromBillButton = args['fromButton']?.toString() == 'BillButton';
    print("🔍 fromBillButton: $fromBillButton");
    _findOrderController.findOrderCont(orderId);
    _loadIsAppActiveStatus();
  }
  Future<void> _loadIsAppActiveStatus() async {
    final prefs = await SharedPreferencesService.getInstance();
    setState(() {
      _isAppActive = prefs.getInt(AppKeys.isAppActiveKey) ?? 0;
    });
  }
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final shouldLeave = await DialogUtil.showConfirmDialog(
          context,
          title: 'Leave Order',
          content: 'Are you sure you want to leave this order?',
          cancelText: 'No',
          confirmText: 'Yes',
          confirmColor: AppColors.confirmGreen,
        );
        return shouldLeave ?? false;
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: "Order Summary",
          showBack: true,
          onBack: () async {
            final shouldLeave = await DialogUtil.showConfirmDialog(
              context,
              title: 'Leave Order',
              content: 'Are you sure you want to leave this order?',
              cancelText: 'No',
              confirmText: 'Yes',
              confirmColor: AppColors.confirmGreen,
            );
            if (shouldLeave == true) {
              Navigator.of(context).pop();
            }
          },
        ),
        body: Obx(() {
          if(_findOrderController.isLoading.value){
            return const Center(child: CircularProgressIndicator(),);
          }

          final products = _findOrderController.productDetails;
          if (products.isEmpty) {
            return const Center(child: Text("No product found.", style: TextStyle(fontSize: 12),));
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final item = products[index];
                    /// delete when wnabled swipe
                    return OrderProductCard(
                      name: item['name'],
                      image: item['image'],
                      amount: item['amount'].toString(),
                      quantity: item['quantity'],
                      total: item['total'],
                      itemId: item['itemId'],
                    );
                    /// 🔄 CHANGED: enabled swipe to delete just uncomment
                    // return Dismissible(
                    //   key: Key(item['itemId']),
                    //   direction: DismissDirection.endToStart,
                    //   background: Container(
                    //     alignment: Alignment.centerRight,
                    //     padding: const EdgeInsets.symmetric(horizontal: 20),
                    //     color: Colors.redAccent,
                    //     child: const Icon(Icons.delete, color: Colors.white),
                    //   ),
                    //   confirmDismiss: (direction) async {
                    //     return await DialogUtil.showConfirmDialog(
                    //       context,
                    //       title: "Remove Item",
                    //       content: "Are you sure you want to remove this item from the order?",
                    //       cancelText: 'No',
                    //       confirmText: 'Yes',
                    //       confirmColor: AppColors.alertRed,
                    //     );
                    //   },
                    //   onDismissed: (direction) {
                    //     _findOrderController.removeItem(item['itemId']); // 🔄 CHANGED
                    //
                    //     ScaffoldMessenger.of(context).showSnackBar(
                    //       SnackBar(
                    //         content: Text("${item['name']} removed"),
                    //         action: SnackBarAction(
                    //           label: "UNDO",
                    //           onPressed: () {
                    //             _findOrderController.productDetails.insert(index, item); // 🔄 CHANGED
                    //           },
                    //         ),
                    //       ),
                    //     );
                    //   },
                    //   child: OrderProductCard(
                    //     name: item['name'],
                    //     image: item['image'],
                    //     amount: item['amount'].toString(),
                    //     quantity: item['quantity'],
                    //     total: item['total'],
                    //     itemId: item['itemId'],
                    //   ),
                    // );
                  },
                ),
              ),
              Container(
                padding: EdgeInsets.only(
                  bottom: 16 + MediaQuery.of(context).padding.bottom,
                  left: 12,
                  right: 12,
                  top: 12,
                ),
                color: AppColors.lighterGrey,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          "Total:",
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.confirmGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          "₹ ${_findOrderController.finalAmount.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.black,
                          ),
                        ),
                      ],
                    ),


              CustomButton(
              text: _isPrinting ? "Preparing..." : "Print",
                onTap: _isPrinting
                    ? null
                    : () async {
                  setState(() => _isPrinting = true);

                  try {
                    if (_isAppActive == 0) {
                      _showSubscriptionDialog(context);
                      return;
                    }

                    await _speakAmount(_findOrderController.finalAmount);

                    final now = DateTime.now();
                    final formattedDate = "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}";
                    final formattedTime = TimeOfDay.fromDateTime(now).format(context);
                    final orderId = _findOrderController.currentOrderId.value;

                    final prefs = await SharedPreferencesService.getInstance();
                    final logoPath = prefs.getString(AppKeys.logoKey);
                    final shopName = prefs.getString(AppKeys.shopnameKey) ?? "My Shop";
                    final address = prefs.getString(AppKeys.address) ?? "";
                    final logoUrl = (logoPath != null && logoPath.isNotEmpty)
                        ? '${ApiConstants.ImageBaseUrl}/$logoPath'
                        : null;

                    final isReady = await BluetoothUtils.preparePrinterConnection(context);
                    if (!isReady) {
                      Fluttertoast.showToast(msg: "Printer connection failed.");
                      return;
                    }

                    if (fromBillButton) {
                      Map<Product, int> productCounts = {
                        for (var item in _findOrderController.productDetails)
                          Product(
                            id: item['itemId'],
                            name: item['name'],
                            price: item['amount'].toString(),
                          ): item['quantity'].value,
                      };
                      final customerMobile = _findOrderController.orderData.value?.customerMobile ?? "N/A";

                      await PrinterService.printBill(
                        context,
                        productCounts,
                        formattedDate,
                        formattedTime,
                        _findOrderController,
                        shopName: shopName,
                        address: address,
                        logoUrl: logoUrl,
                        customerMobile: customerMobile,
                      );
                    } else {
                      final customerName = _findOrderController.orderData.value?.customerName ?? "N/A";
                      final customerMobile = _findOrderController.orderData.value?.customerMobile ?? "N/A";

                      await PrinterService.printTextInvoice(
                        context: context,
                        products: products,
                        orderId: orderId,
                        customerName: customerName,
                        customerMobile: customerMobile,
                        date: formattedDate,
                        time: formattedTime,
                        controller: _findOrderController,
                        shopName: shopName,
                        address: address,
                        logoUrl: logoUrl,
                      );
                    }

                    await _completeOrderControllar.completeOrderCont(
                      _paymentMethodController.selectedPaymentMethod.toLowerCase(),
                      orderId,
                    );

                    Fluttertoast.showToast(msg: "Printed successfully");
                  } catch (e) {
                    Fluttertoast.showToast(msg: "Error during print: $e");
                  } finally {
                    setState(() => _isPrinting = false);
                  }
                },
                width: 180,
              )

              // CustomButton(
                    //   text: "Print",
                    //   onTap: () async {
                    //     if (_isAppActive == 0) {
                    //       _showSubscriptionDialog(context);
                    //       return;
                    //     }
                    //     await _speakAmount(_findOrderController.finalAmount);
                    //     final now = DateTime.now();
                    //     final formattedDate = "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}";
                    //     final formattedTime = TimeOfDay.fromDateTime(now).format(context);
                    //     final orderId = _findOrderController.currentOrderId.value;
                    //     final prefs = await SharedPreferencesService.getInstance();
                    //     final logoPath = prefs.getString(AppKeys.logoKey);
                    //     final shopName = prefs.getString(AppKeys.shopnameKey) ?? "My Shop";
                    //     final address = prefs.getString(AppKeys.address) ?? "";
                    //     final logoUrl = (logoPath != null && logoPath.isNotEmpty)
                    //         ? '${ApiConstants.ImageBaseUrl}/$logoPath'
                    //         : null;
                    //
                    //     if (fromBillButton) {
                    //       Map<Product, int> productCounts = {
                    //         for (var item in _findOrderController.productDetails)
                    //           Product(
                    //             id: item['itemId'],
                    //             name: item['name'],
                    //             price: item['amount'].toString(),
                    //           ): item['quantity'].value,
                    //       };
                    //       final customerMobile = _findOrderController.orderData.value?.customerMobile ?? "N/A";
                    //       // print("🧾 Calling PrinterService.printBill with:");
                    //       // print("Shop Name: $shopName");
                    //       // print("Address: $address");
                    //       // print("Logo Path: $logoPath");
                    //       // print("Logo URL: $logoUrl");
                    //       // print("Order ID: $orderId");
                    //       // print("Date: $formattedDate");
                    //       // print("Time: $formattedTime");
                    //       // print("Customer Mobile: $customerMobile");
                    //       // productCounts.forEach((product, quantity) {
                    //       //   print(" - Product: ${product.name}, Qty: $quantity, Rate: ${product.price}");
                    //       // });
                    //       await PrinterService.printBill(context, productCounts, formattedDate, formattedTime,_findOrderController,shopName: shopName,address:address,
                    //         logoUrl: logoUrl,
                    //         customerMobile: customerMobile,);
                    //       await _completeOrderControllar.completeOrderCont(_paymentMethodController.selectedPaymentMethod.toLowerCase(), orderId);
                    //
                    //     } else {
                    //       final customerName = _findOrderController.orderData.value?.customerName ?? "N/A";
                    //       final customerMobile = _findOrderController.orderData.value?.customerMobile ?? "N/A";
                    //       // print("🧾 Calling PrinterService.printBill with:");
                    //       // print("Shop Name: $shopName");
                    //       // print("Address: $address");
                    //       // print("Logo Path: $logoPath");
                    //       // print("Logo URL: $logoUrl");
                    //       // print("Order ID: $orderId");
                    //       // print("Date: $formattedDate");
                    //       // print("Time: $formattedTime");
                    //       // print("Customer Mobile: $customerMobile");
                    //
                    //       await PrinterService.printTextInvoice(
                    //         context: context,
                    //         products: products,
                    //         orderId: orderId,
                    //         customerName: customerName,
                    //         customerMobile: customerMobile,
                    //         date: formattedDate,
                    //         time: formattedTime,
                    //         controller: _findOrderController,
                    //         shopName: shopName,
                    //         address: address,
                    //         logoUrl: logoUrl,
                    //       );
                    //       await _completeOrderControllar.completeOrderCont(_paymentMethodController.selectedPaymentMethod.toLowerCase(), orderId);
                    //     }
                    //   },
                    //   width: 180,
                    // ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
  void _showSubscriptionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Subscription Required",style: TextStyle(fontSize: 20),),
        content: const Text("To print, please activate your subscription.",style: TextStyle(fontSize: 14, color: AppColors.hintTextGrey),),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Later"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _launchURL("https://uxbill.com/");
            },
            child: const Text("Subscribe Now"),
          ),
        ],
      ),
    );
  }
  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
  // Future<void> _speakAmount(double amount) async {
  //   await flutterTts.setLanguage("en-IN");
  //   await flutterTts.setPitch(1.0);
  //   await flutterTts.speak("Total amount is ₹${amount.toStringAsFixed(2)}");
  // }
  Future<void> _speakAmount(double amount) async {
    await flutterTts.setLanguage("hi-IN");
    await flutterTts.setPitch(1.0);
    await flutterTts.speak("कुल राशि ₹${amount.toStringAsFixed(2)}");
  }


}
