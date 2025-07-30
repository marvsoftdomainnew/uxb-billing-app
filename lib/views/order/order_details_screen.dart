import 'package:billing_app/widgets/custom_appBar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../viewmodels/find_order_controller.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  final FindOrderController controller = Get.put(FindOrderController());

  @override
  void initState() {
    super.initState();

    final args = Get.arguments;
    final orderId = args['orderId'];

    if (orderId != null) {
      controller.findOrderCont(orderId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Order Details',
        showBack: true,
        onBack: () => Navigator.of(context).pop(),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final order = controller.orderData.value;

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
                    itemCount: controller.productDetails.length,
                    separatorBuilder: (_, __) => const Divider(height: 16),
                    itemBuilder: (context, index) {
                      final item = controller.productDetails[index];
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
                      "₹${controller.finalAmount.toStringAsFixed(2)}",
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
