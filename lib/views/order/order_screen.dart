import 'package:billing_app/roots/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../models/responses/get_order_response.dart';
import '../../viewmodels/get_order_controller.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final GetOrderController getOrderController = Get.put(GetOrderController());
  DateTime? fromDate;
  DateTime? toDate;

  @override
  void initState() {
    super.initState();
    getOrderController.getOrders();
  }

  Future<void> _pickFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: fromDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        fromDate = picked;
        toDate = null; // reset toDate when fromDate changes
      });
    }
  }

  Future<void> _pickToDate() async {
    if (fromDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select From Date first")),
      );
      return;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: toDate ?? fromDate!,
      firstDate: fromDate!,
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        toDate = picked;
      });
    }
  }

  void _clearDates() {
    setState(() {
      fromDate = null;
      toDate = null;
    });
  }

  bool _isWithinRange(DateTime date) {
    final localDate = date.toLocal();
    final from = fromDate != null ? DateTime(fromDate!.year, fromDate!.month, fromDate!.day) : null;
    final to = toDate != null ? DateTime(toDate!.year, toDate!.month, toDate!.day, 23, 59, 59) : null;

    if (from != null && localDate.isBefore(from)) return false;
    if (to != null && localDate.isAfter(to)) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (getOrderController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final orders = getOrderController.orderList;

        if (orders.isEmpty) {
          return const Center(child: Text("No orders found.", style: TextStyle(fontSize: 12),));
        }

        final sortedOrders = [...orders];
        sortedOrders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        final showFiltered = fromDate != null || toDate != null;
        final filteredOrders = sortedOrders.where((order) => _isWithinRange(order.createdAt)).toList();

        final displayOrders = showFiltered ? filteredOrders : sortedOrders;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 12, top: 12),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickFromDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          fromDate != null
                              ? DateFormat('dd MMM yyyy').format(fromDate!)
                              : 'From Date',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickToDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          toDate != null
                              ? DateFormat('dd MMM yyyy').format(toDate!)
                              : 'To Date',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: _clearDates,
                  )
                ],
              ),
            ),
            Expanded(
              child: displayOrders.isNotEmpty
                  ? ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: displayOrders.length,
                itemBuilder: (context, index) {
                  final OrderData order = displayOrders[index];
                  return OrderCard(order: order);
                },
              )
                  : const Center(child: Text("No orders found.")),
            ),
          ],
        );
      }),
    );
  }
}



class OrderCard extends StatelessWidget {
  final OrderData order;

  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final DateFormat formatter = DateFormat('dd MMM yyyy, hh:mm a');
    final String formattedDate = formatter.format(order.createdAt.toLocal());

    return GestureDetector(
      onTap: () {
        if (order.status.toLowerCase() == 'completed') {
          Get.toNamed(AppRoutes.orderDetail, arguments: {'orderId': order.id});
        } else {
          Get.toNamed(AppRoutes.orderSummaryScreen, arguments: {'orderId': order.id});
        }
      },

      child: Card(
        elevation: 3,
        margin: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow("Order No", order.orderNo),
              const SizedBox(height: 6),
              _buildInfoRow("Amount", "₹ ${order.amount}", valueColor: Colors.green),
              const SizedBox(height: 6),
              _buildInfoRow("Payment Mode", order.paymentMode.capitalize ?? ''),
              const SizedBox(height: 6),
              _buildInfoRow("Status", order.status.capitalize ?? '', isStatus: true),
              const SizedBox(height: 6),
              _buildInfoRow("Created At", formattedDate),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isStatus = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        Container(
          padding: isStatus
              ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
              : EdgeInsets.zero,
          decoration: isStatus
              ? BoxDecoration(
            color: _getStatusColor(order.status).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          )
              : null,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isStatus
                  ? _getStatusColor(order.status)
                  : valueColor ?? AppColors.black,
            ),
          ),
        ),
      ],
    );
  }


  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }
}
