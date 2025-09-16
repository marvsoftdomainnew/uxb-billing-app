import 'package:fluttertoast/fluttertoast.dart';
import 'package:uxb/widgets/custom_appBar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/helpers/print_helper.dart';
import '../../viewmodels/find_order_controller.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  final FindOrderController _findOrderController = Get.put(FindOrderController());
  bool _isPrinting = false;

  @override
  void initState() {
    super.initState();

    final args = Get.arguments;
    final orderId = args['orderId'];

    if (orderId != null) {
      _findOrderController.findOrderCont(orderId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Order Details',
        showBack: true,
        onBack: () => Navigator.of(context).pop(),
        showIcon: true,
        actionIcon: Icons.local_printshop_rounded,
        isActionLoading: _isPrinting,
        onActionTap: () async {
          if (_isPrinting) return;
          setState(() => _isPrinting = true);
          try {
            await PrintHelper.startPrinting(
              context,
              _findOrderController,
              fromBillButton: false,
            );
          } catch (e) {
            Fluttertoast.showToast(msg: "Error: $e");
          } finally {
            setState(() => _isPrinting = false);
          }
        },
      ),
      body: SafeArea(
        child: Obx(() {
          if (_findOrderController.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final order = _findOrderController.orderData.value;

          if (order == null) {
            return const Center(child: Text("Order not found"));
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Order No: ${order.orderNo}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Row(children: [
                          Expanded(child: Text("Customer: ${order.customerName}")),
                          Expanded(child: Text("Mobile: ${order.customerMobile}"),),

                        ],),
                        Row(children: [
                          Expanded(child: Text("Payment Mode: ${order.paymentMode}"),),
                          Expanded(child:  Text("Status: ${order.status}"),),


                        ],)

                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                const Text("Items", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),

                Expanded(
                  child: ListView.separated(
                    itemCount: _findOrderController.productDetails.length,
                    separatorBuilder: (_, __) => const Divider(height: 16),
                    itemBuilder: (context, index) {
                      final item = _findOrderController.productDetails[index];
                      return ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        tileColor: Colors.grey[100],
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade100,
                          child: Text("${item['quantity'].value}x", style: const TextStyle(color: Colors.black)),
                        ),
                        title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text("₹${item['amount']}"),
                        trailing: Text(
                          "₹${item['total'].value.toStringAsFixed(2)}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(
                      "₹${_findOrderController.finalAmount.toStringAsFixed(2)}",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
