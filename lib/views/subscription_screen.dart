import 'dart:convert';
import 'dart:math';
import 'package:billing_app/roots/routes.dart';
import 'package:billing_app/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../constants/app_keys.dart';
import '../models/requests/verify_payment_request.dart';
import '../models/responses/subscription_response.dart';
import '../services/sharedpreferences_service.dart';
import '../utils/snackbar_util.dart';
import '../viewmodels/create_order_for_payment_controller.dart';
import '../viewmodels/subscription_controller.dart';
import '../viewmodels/verify_payment_controller.dart';
import '../widgets/custom_appBar.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  late Razorpay _razorpay;
  final SubscriptionController _subscriptionController = Get.put(SubscriptionController());
  final CreateOrderForPaymentController _createOrderForPaymentController = Get.put(CreateOrderForPaymentController());
  final VerifyPaymentController _verifyPaymentController = Get.put(VerifyPaymentController());


  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    _subscriptionController.getSubscriptionList();
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    debugPrint("✅ Payment Success Full Response: ${response.toString()}");
    final internalOrderId = _createOrderForPaymentController.orderId.value;
    if (internalOrderId == null) {
      return;
    }
    final verifyRequest = VerifyPaymentRequest(
      orderId: response.orderId,
      paymentId: response.paymentId,
      signatureId: response.signature,
    );

    final verified = await _verifyPaymentController.verifyPaymentCont(verifyRequest, internalOrderId);

    if (verified) {
      SnackbarUtil.showSuccess("Payment", "Your subscription is now active.");
      Get.offAllNamed(AppRoutes.dashboard);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Payment verification failed")),
      );
    }
  }



  void _handlePaymentError(PaymentFailureResponse response) {
    debugPrint("❌ Payment Failure Full Response: ${response.toString()}");
    debugPrint("❌ Code: ${response.code}");
    debugPrint("❌ Message: ${response.message}");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Payment Failed: ${response.message}")),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint("💼 External Wallet Full Response: ${response.toString()}");
    debugPrint("💼 Wallet Name: ${response.walletName}");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("External Wallet: ${response.walletName}")),
    );
  }

  Future<void> _startPayment(SubscriptionModel sub) async {
    try {
      final prefs = await SharedPreferencesService.getInstance();
      final userJson = prefs.getString(AppKeys.userData);

      if (userJson == null) {
        debugPrint("User data not found in shared preferences.");
        return;
      }

      final Map<String, dynamic> userMap = jsonDecode(userJson);
      final String? mobile = userMap['mobile'];
      final String? email = userMap['email'];

      final orderData = await _createOrderForPaymentController.createOrderPaymentCont(sub.id ?? '');
      if (orderData == null) return;

      var options = {
        // 'key': 'rzp_live_ufCdMyrokyKuiq',
        'key': 'rzp_test_odeZJiPaBNcGQX',
        'amount': (orderData.pricingTotalAmount ?? 0) * 100, // in paisa
        'order_id': orderData.rzpOrderId,
        'name': sub.name ?? '',
        'description': sub.description ?? '',
        'prefill': {
          'contact': mobile ?? '',
          'email': email ?? '',
        },
      };
      debugPrint("🧾 Razorpay Payment Options:\n${jsonEncode(options)}");
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Payment error: $e');
    }
  }


  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: CustomAppBar(title: "Subscriptions",showBack: true,onBack: () => Navigator.of(context).pop(),),
      body: SafeArea(
        child: Obx(() {
          if (_subscriptionController.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final subscriptions = _subscriptionController.subscriptions;

          if (subscriptions.isEmpty) {
            return const Center(child: Text("No subscriptions found.", style: TextStyle(fontSize: 12),));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: subscriptions.length,
            itemBuilder: (context, index) {
              final sub = subscriptions[index];
              return SubscriptionCard(sub: sub, onBuy: () => _startPayment(sub));
            },
          );
        }),
      ),
    );
  }
}


class SubscriptionCard extends StatelessWidget {
  final SubscriptionModel sub;
  final VoidCallback onBuy;

  const SubscriptionCard({
    super.key,
    required this.sub,
    required this.onBuy,
  });

  Color get randomBgColor {
    final List<Color> colors = [
      Colors.blue.shade400,
      Colors.green.shade500,
    ];
    return colors[Random().nextInt(colors.length)];
  }

  String formatAmount(String? amount) {
    if (amount == null || amount.isEmpty) return '0';
    final value = double.tryParse(amount) ?? 0.0;
    return value.truncateToDouble() == value
        ? value.toInt().toString()
        : value.toStringAsFixed(2);
  }
  String formatcalculate(double amount) {
    return amount.truncateToDouble() == amount
        ? amount.toInt().toString()
        : amount.toStringAsFixed(2);
  }
  @override
  Widget build(BuildContext context) {
    final Color bgColor = randomBgColor;
    // final bool isActive = (sub.status ?? "").toLowerCase() == "active";

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Expanded(
                flex: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sub.name ?? 'Subscription',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      sub.description ?? 'No description',
                      style: const TextStyle(
                        color: Colors.white70,
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 10),
                    if ((double.tryParse(sub.discount ?? '0') ?? 0) > 0)
                      Text(
                        "${formatAmount(sub.discount)}% OFF",
                        style: const TextStyle(
                          color: Colors.yellow,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if ((double.tryParse(sub.discount ?? '0') ?? 0) > 0)
                      Text(
                        "Over ₹${formatAmount(sub.renewPrice)}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: Colors.white,
                        ),
                      ),

                    Text(
                      "₹${formatcalculate(_calculateFinalAmount(sub.renewPrice, sub.discount))}",
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

            ],
          ),
          const SizedBox(height: 10),

          // Validity and Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Validity period: ${sub.duration ?? 'N/A'} Months",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
              CustomButton(
                text: "Renew",
                onTap: onBuy ,
                width: 80,
                height: 35,
                backgroundColor: Colors.white,
                textColor: bgColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

double _calculateFinalAmount(String? priceStr, String? discountStr) {
  double price = double.tryParse(priceStr ?? '0') ?? 0.0;
  double discountPercent = double.tryParse(discountStr ?? '0') ?? 0.0;
  // Apply % discount
  double discountAmount = price * discountPercent / 100;
  double finalAmount = price - discountAmount;
  // Never return a negative value
  return finalAmount < 0 ? 0 : finalAmount;
}



class TicketClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const radius = 12.0;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height / 2 - radius)
      ..arcToPoint(Offset(size.width, size.height / 2 + radius),
          radius: const Radius.circular(radius), clockwise: false)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, size.height / 2 + radius)
      ..arcToPoint(Offset(0, size.height / 2 - radius),
          radius: const Radius.circular(radius), clockwise: false)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(TicketClipper oldClipper) => false;
}
