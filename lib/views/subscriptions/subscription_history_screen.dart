import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../Constants/app_colors.dart';
import '../../models/responses/subscription_history_response.dart';
import '../../viewmodels/subscription_history_controller.dart';
import '../../widgets/custom_appBar.dart';

class SubscriptionHistoryScreen extends StatefulWidget {
  const SubscriptionHistoryScreen({super.key});

  @override
  State<SubscriptionHistoryScreen> createState() => _SubscriptionHistoryScreenState();
}

class _SubscriptionHistoryScreenState extends State<SubscriptionHistoryScreen> {
  final SubscriptionHistoryController controller = Get.put(SubscriptionHistoryController());

  @override
  void initState() {
    super.initState();
    controller.getSubscriptionHistory();
  }

  String formatDate(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final dateTime = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(dateTime);
    } catch (e) {
      return dateStr;
    }
  }

  Color statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'expired':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
      title: 'Subscription history',
      showBack: true,
      onBack: () => Navigator.of(context).pop(),
    ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.subscriptionList.isEmpty) {
          return const Center(child: Text("No subscription history found."));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: controller.subscriptionList.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final SubscriptionData sub = controller.subscriptionList[index];
            return Container(
              decoration: BoxDecoration(
                color: AppColors.extraLightestPrimary,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.lighterPrimary),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Title Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Subscription",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Chip(
                          label: Text(
                            sub.status?.capitalize ?? "Unknown",
                            style: const TextStyle(color: Colors.white),
                          ),
                          backgroundColor: statusColor(sub.status),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    /// Details
                    Row(
                      children: [
                        const Icon(Icons.calendar_month_outlined, size: 18),
                        const SizedBox(width: 6),
                        Text("Duration: ${sub.duration ?? 0} month"),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.play_circle_outline, size: 18),
                        const SizedBox(width: 6),
                        Text("Start: ${formatDate(sub.activateAt)}"),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.stop_circle_outlined, size: 18),
                        const SizedBox(width: 6),
                        Text("End: ${formatDate(sub.expireAt)}"),
                      ],
                    ),

                    // if (sub.transactionId != null) ...[
                    //   const SizedBox(height: 6),
                    //   Row(
                    //     children: [
                    //       const Icon(Icons.receipt_long, size: 18),
                    //       const SizedBox(width: 6),
                    //       Expanded(
                    //         child: Text(
                    //           "Txn ID: ${sub.transactionId}",
                    //           overflow: TextOverflow.ellipsis,
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ],
                  ],
                ),
              );
          },
        );
      }),
    );
  }
}
