import 'package:billing_app/viewmodels/logout_controller.dart';
import 'package:billing_app/views/dashboard/home/widget/dashboard_item_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../constants/app_colors.dart';
import '../../../models/responses/get_order_response.dart';
import '../../../models/responses/otp_verification_response.dart';
import '../../../viewmodels/get_dashboard_controllar.dart';
import '../../../viewmodels/get_order_controller.dart';
import '../../../viewmodels/get_profile_controllar.dart';
import 'model/dashboard_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GetProfileControllar _profileControllar = Get.put(GetProfileControllar());
  final GetOrderController getOrderController = Get.put(GetOrderController());
  final GetDashboardControllar _getDashboardControllar = Get.put(GetDashboardControllar());
  late LogoutController _logout = Get.put(LogoutController());

  UserModel? user;
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  void _loadData() async {
    await _profileControllar.getProfileData();
    final profile = _profileControllar.userProfile.value;
    if (profile != null && profile.freeTrial == 0) {
      _showTrialEndedDialog();
      return;
    }
    await _getDashboardControllar.getDashboardCont();
    getOrderController.getOrders();
  }
  // void _logoutAndNavigateToLogin() async {
  //   await Future.delayed(const Duration(milliseconds: 500));
  //   _logout.logoutUser();
  // }
  void _showTrialEndedDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false, // Prevent back and outside tap
      barrierColor: Colors.black.withOpacity(0.6),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        final screenWidth = MediaQuery.of(context).size.width;
        final titleFontSize = screenWidth * 0.05;
        final bodyFontSize = screenWidth * 0.035;

        return WillPopScope(
          onWillPop: () async {
            SystemNavigator.pop();
            return false;
          },
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_clock, size: 60, color: Colors.redAccent),
                    const SizedBox(height: 16),
                    Text(
                      "Free Trial Ended",
                      style: TextStyle(
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Your free trial has ended. To continue using the app, please subscribe.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: bodyFontSize, color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        _launchURL("https://uxbill.com/");
                        _logout.logoutUser();
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        backgroundColor: Colors.deepPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "Subscribe Now",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double cardWidth = (screenSize.width - 16 * 2 - 12) / 2; // padding and spacing
    final double cardHeight = cardWidth * 0.5;

    final List<DashboardItem> items = [
      DashboardItem(
        icon: LucideIcons.shoppingCart,
        label: 'Today Orders',
        color: Colors.teal,
        value: Obx(() => Text("${_getDashboardControllar.orderCount.value}")),
        summary: 'Total number of orders placed today.',
        onTap: () => _showOrderPopup("Today Orders", LucideIcons.shoppingCart, Colors.teal),
      ),
      DashboardItem(
        icon: LucideIcons.banknote,
        label: 'Cash Amount',
        color: Colors.orangeAccent,
        value: Obx(() => Text("${_getDashboardControllar.cash.value}")),
        summary: 'Total number of orders placed today.',
      ),
      DashboardItem(
        icon: LucideIcons.layers,
        label: 'Today Sales',
        color: Colors.green,
        value: Obx(() => Text("${_getDashboardControllar.saleToday.value}")),
        summary: 'Total number of orders placed today.',
      ),
      DashboardItem(
        icon: LucideIcons.qrCode,
        label: 'UPI Amount',
        color: Colors.blueAccent,
        value: Obx(() => Text("${_getDashboardControllar.upi.value}")),
        summary: 'Total number of orders placed today.',
      ),
      // DashboardItem(
      //   icon: LucideIcons.receipt,
      //   label: 'KOT Report',
      //   color: Colors.indigo,
      //   value: Obx(() => Text("${_getDashboardControllar.kot.value}")),
      //   summary: 'Total number of orders placed today.',
      // ),
      DashboardItem(
        icon: LucideIcons.creditCard,
        label: 'Card Amount',
        color: Colors.teal,
        value: Obx(() => Text("${_getDashboardControllar.card.value}")),
        summary: 'Total number of orders placed today.',
      ),
    ];
    final DashboardItem todayOrderItem = items.first;
    final List<DashboardItem> remainingItems = items.sublist(1);

    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          final profile = _profileControllar.userProfile.value;
          return Column(
            children: [
              if (profile?.isAppActive == 0) _buildSubscriptionCard(),
              const SizedBox(height: 16),
              // Full width Today Orders Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DashboardCard(
                  item: todayOrderItem,
                  width: double.infinity,
                  height: cardHeight,
                ),
              ),
              // Remaining cards in grid
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: remainingItems.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: cardWidth / cardHeight,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemBuilder: (context, index) {
                      final item = remainingItems[index];
                      return DashboardCard(
                        item: item,
                        width: cardWidth,
                        height: cardHeight,
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildSubscriptionCard() {
    final profile = _profileControllar.userProfile.value;
    final screenWidth = MediaQuery.of(context).size.width;
    final titleFontSize = screenWidth * 0.045;
    final bodyFontSize = screenWidth * 0.031;
    final iconSize = screenWidth * 0.060;
    final buttonFontSize = screenWidth * 0.031;
    final buttonHeight = screenWidth * 0.085;
    final expiryDateStr = profile?.freeTrialExpiry != null
        ? DateFormat('dd MMM yyyy').format(DateTime.tryParse(profile!.freeTrialExpiry) ?? DateTime.now())
        : '';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 16),
            padding: EdgeInsets.all(screenWidth * 0.04),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.indigo, Colors.purple],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row: Icon + Title
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.white, size: iconSize),
                    const SizedBox(width: 12),
                    Text(
                      "Subscription",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Description
                Text(
                  "Your subscription plan is pending. Please subscribe to continue using premium features.",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: bodyFontSize,
                  ),
                  maxLines: 4,
                ),
                const SizedBox(height: 8),

                // Subscribe Button
                Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    height: buttonHeight,
                    child: ElevatedButton(
                      onPressed: () => _launchURL("https://uxbill.com/"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.purple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      child: Text(
                        "Subscribe",
                        style: TextStyle(fontSize: buttonFontSize),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 🎉 Free Trial Banner
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orangeAccent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "Free Trial until $expiryDateStr",
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );


    // return Padding(
    //   padding: const EdgeInsets.symmetric(horizontal: 16.0),
    //   child: Container(
    //     margin: const EdgeInsets.only(top: 16),
    //     padding: EdgeInsets.all(screenWidth * 0.04),
    //     decoration: BoxDecoration(
    //       gradient: const LinearGradient(
    //         colors: [Colors.indigo, Colors.purple],
    //         begin: Alignment.topLeft,
    //         end: Alignment.bottomRight,
    //       ),
    //       borderRadius: BorderRadius.circular(16),
    //       boxShadow: const [
    //         BoxShadow(
    //           color: Colors.black12,
    //           blurRadius: 10,
    //           offset: Offset(0, 4),
    //         )
    //       ],
    //     ),
    //     child: Column(
    //       crossAxisAlignment: CrossAxisAlignment.start,
    //       children: [
    //         /// Row: Icon + Title
    //         Row(
    //           crossAxisAlignment: CrossAxisAlignment.center,
    //           children: [
    //             Icon(Icons.warning_amber_rounded, color: Colors.white, size: iconSize),
    //             const SizedBox(width: 12),
    //             Text(
    //               "Subscription",
    //               style: TextStyle(
    //                 color: Colors.white,
    //                 fontSize: titleFontSize,
    //                 fontWeight: FontWeight.bold,
    //               ),
    //             ),
    //           ],
    //         ),
    //
    //         const SizedBox(height: 8),
    //
    //         /// Description
    //         Text(
    //           "Your subscription plan has pending. Please subscribe to continue using premium features.",
    //           style: TextStyle(
    //             color: Colors.white70,
    //             fontSize: bodyFontSize,
    //           ),
    //           maxLines: 4,
    //         ),
    //         const SizedBox(height: 8),
    //
    //         /// Subscribe Button aligned to right
    //         Align(
    //           alignment: Alignment.centerLeft,
    //           child: SizedBox(
    //             height: buttonHeight,
    //             child: ElevatedButton(
    //               onPressed: () {
    //                 _launchURL("https://uxbill.com/");
    //               },
    //               style: ElevatedButton.styleFrom(
    //                 backgroundColor: Colors.white,
    //                 foregroundColor: Colors.purple,
    //                 shape: RoundedRectangleBorder(
    //                   borderRadius: BorderRadius.circular(12),
    //                 ),
    //                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    //               ),
    //               child: Text(
    //                 "Subscribe",
    //                 style: TextStyle(fontSize: buttonFontSize),
    //                 textAlign: TextAlign.center,
    //               ),
    //             ),
    //           ),
    //         ),
    //       ],
    //     ),
    //   ),
    // );

  }


  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
  Widget _buildStatRow(String label, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('${label} :', style: const TextStyle(fontSize: 14, color: Colors.grey)),
          const SizedBox(width: 16,),
          Text("$count", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showOrderPopup(String title, IconData icon, Color color) {
    final allOrders = getOrderController.orderList;

    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final todayEnd = todayStart.add(const Duration(days: 1)).subtract(const Duration(milliseconds: 1));

    final todayOrders = allOrders.where((order) {
      final created = order.createdAt.toLocal();
      return created.isAfter(todayStart) && created.isBefore(todayEnd);
    }).toList();

    final totalOrders = allOrders.length;
    final completedOrders = allOrders.where((o) => o.status.toLowerCase() == "completed").length;
    final cancelledOrders = allOrders.where((o) => o.status.toLowerCase() == "cancelled").length;
    final pendingOrders = allOrders.where((o) => o.status.toLowerCase() == "pending").length;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40), // 40 bottom margin for safe area
              children: [
                Row(
                  children: [
                    Icon(icon, size: 40, color: color),
                    const SizedBox(width: 32),
                    Text(
                      '$title :',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '${todayOrders.length}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatRow("Total Orders", totalOrders),
                    _buildStatRow("Completed Orders", completedOrders),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatRow("Cancelled Orders", cancelledOrders),
                    _buildStatRow("Pending Orders", pendingOrders),
                  ],
                ),
                const SizedBox(height: 16),
                if (todayOrders.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Today’s Orders :",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...todayOrders
                      .asMap()
                      .entries
                      .map((entry) {
                    final index = entry.key;
                    final order = entry.value;
                    return Column(
                      children: [
                        _buildOrderTile(order),
                        if (index == todayOrders.length - 1)
                          const SizedBox(height:10),
                      ],
                    );
                  })
                      .toList(),
                ] else
                  const Text(
                    "No orders for today.",
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildOrderTile(OrderData order) {
    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(order.createdAt.toLocal());
    final statusColor = _getStatusColor(order.status);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(

        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        title: Text(
          "Order No: ${order.orderNo}",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Amount: ₹ ${order.amount}",
              style: const TextStyle(fontSize: 12,color: AppColors.confirmGreen,fontWeight: FontWeight.bold),
            ),
            Text(
              "Status: ${order.status.capitalize ?? ''}",
              style: TextStyle(fontSize: 12, color: statusColor),
            ),
            Text(
              "Created At: $dateStr",
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              order.paymentMode.capitalize ?? '',
              style: const TextStyle(fontSize: 12, ),
            ),
            const SizedBox(height: 10),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade600),
          ],
        ),
        onTap: () {
          // Navigate or handle tap
        },
      ),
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


