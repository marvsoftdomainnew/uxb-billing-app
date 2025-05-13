
import 'dart:async';
import 'package:billing_app/viewmodels/otp_verification_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../dashboard_screen.dart';
import '../../constants/app_colors.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode()); // Adjusted to 6
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController()); // Adjusted to 6
  final OtpVerificationController _otpVerificationController = Get.put(OtpVerificationController());

  int _secondsRemaining = 25;
  late Timer _timer;
  int otp = 0;
  String mobile = "";

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>;
    otp = args['otp'] ?? 0;
    mobile = args['mobile'].toString();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNodes[0].requestFocus());
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        timer.cancel();
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  Widget _otpBox(int index) {
    return SizedBox(
      width: 45,
      height: 45,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        maxLength: 1,
        textAlign: TextAlign.center,
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          counterText: "",
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
        onChanged: (value) {
          if (value.length == 1 && index < 5) {
            _focusNodes[index + 1].requestFocus();
          } else if (value.isEmpty && index > 0) {
            _focusNodes[index - 1].requestFocus();
          }
        },
      ),
    );
  }


  void _onVerifyPressed() async {
    String enteredOtp = _controllers.map((c) => c.text).join();

    if (enteredOtp.length == 6 && int.tryParse(enteredOtp) != null) {
      _otpVerificationController.isLoading.value = true;

      await _otpVerificationController.verifyOtp(
        mobile: int.parse(mobile),
        otp: int.parse(enteredOtp),
      );

      _otpVerificationController.isLoading.value = false;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter valid 6-digit OTP"), backgroundColor: Colors.red),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.only(left: 16,right: 16,top:30,),
            child: Column(
              children: [
                const Icon(Icons.business, size: 100, color: AppColors.primary),
                const SizedBox(height: 10),
                const Text("UXB v37.7 a", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                const SizedBox(height: 20),
                const Text("Enter OTP", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(
                  "OTP SENT TO +91 $mobile",
                  style: const TextStyle(color: Colors.grey),
                ),
                Text("$otp"),  // Displays OTP (optional)
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(6, _otpBox),  // Generates 6 OTP boxes
                ),
                const SizedBox(height: 30),
                Text(
                  _secondsRemaining > 0
                      ? "RESEND OTP IN $_secondsRemaining SECONDS"
                      : "RESEND OTP",
                  style: TextStyle(
                    color: _secondsRemaining > 0 ? Colors.grey : AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: Obx(() {
                    return OutlinedButton(
                      onPressed: _otpVerificationController.isLoading.value ? null : _onVerifyPressed,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _otpVerificationController.isLoading.value
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.primary,
                        ),
                      )
                          : const Text(
                        "VERIFY",
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

