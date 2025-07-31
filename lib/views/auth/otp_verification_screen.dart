
import 'dart:async';
import 'package:billing_app/viewmodels/otp_verification_controller.dart';
import 'package:billing_app/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../constants/app_colors.dart';
import '../../viewmodels/login_controller.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode()); // Adjusted to 6
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController()); // Adjusted to 6
  final OtpVerificationController _otpVerificationController = Get.put(OtpVerificationController());
  final LoginController _loginController = Get.put(LoginController());
  String? mobile;
  int _secondsRemaining = 25;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    mobile = Get.arguments?['mobile']?.toString();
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

  // Widget _otpBox(int index) {
  //   return SizedBox(
  //     width: 45,
  //     height: 45,
  //     child: TextField(
  //       controller: _controllers[index],
  //       focusNode: _focusNodes[index],
  //       keyboardType: TextInputType.number,
  //       maxLength: 1,
  //       textAlign: TextAlign.center,
  //       textAlignVertical: TextAlignVertical.center,
  //       style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
  //       decoration: InputDecoration(
  //         counterText: "",
  //         contentPadding: EdgeInsets.zero,
  //         border: OutlineInputBorder(
  //           borderRadius: BorderRadius.circular(10),
  //           borderSide: const BorderSide(color: AppColors.primary),
  //         ),
  //       ),
  //       onChanged: (value) {
  //         if (value.length == 1 && index < 5) {
  //           _focusNodes[index + 1].requestFocus();
  //         } else if (value.isEmpty && index > 0) {
  //           _focusNodes[index - 1].requestFocus();
  //         }
  //       },
  //     ),
  //   );
  // }


  void _onVerifyPressed() async {
    String enteredOtp = _controllers.map((c) => c.text).join();

    if (enteredOtp.length == 6 && int.tryParse(enteredOtp) != null) {
      _otpVerificationController.isLoading.value = true;

      await _otpVerificationController.verifyOtp(
        mobile: int.parse(mobile!),
        otp: int.parse(enteredOtp),
      );

      _otpVerificationController.isLoading.value = false;
    } else {
      _otpError.value = "Please enter valid 6-digit OTP";
    }
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     backgroundColor: AppColors.white,
  //     body: SafeArea(
  //       child: Center(
  //         child: Padding(
  //           padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
  //           child: SingleChildScrollView(
  //             child: ConstrainedBox(
  //               constraints: BoxConstraints(
  //                 minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - 30,
  //               ),
  //               child: IntrinsicHeight(
  //                 child: Column(
  //                   children: [
  //                     Align(
  //                       alignment: Alignment.centerLeft,
  //                       child: Container(
  //                         decoration: BoxDecoration(
  //                           color:AppColors.extraLightestPrimary,
  //                           borderRadius: BorderRadius.circular(12),
  //                           border: Border.all(
  //                             color: Colors.grey.shade300,
  //                             width: 0.5,
  //                           ),
  //                         ),
  //                         child: IconButton(
  //                           icon: const Icon(
  //                             Icons.arrow_back,
  //                             color: AppColors.lighterPrimary,
  //                           ),
  //                           onPressed: () {
  //                             Get.back();
  //                           },
  //                         ),
  //                       ),
  //                     ),
  //
  //                     const SizedBox(height: 40),
  //                     Container(
  //                       width: 100,
  //                       height: 100,
  //                       decoration: BoxDecoration(
  //                         shape: BoxShape.circle,
  //                         border: Border.all(color: AppColors.primary, width: 2),
  //                         boxShadow: [
  //                           BoxShadow(
  //                             color: Colors.black12,
  //                             blurRadius: 4,
  //                             offset: Offset(0, 2),
  //                           ),
  //                         ],
  //                       ),
  //                       child: ClipOval(
  //                         child: Image.asset(
  //                           'lib/assets/images/logo.png',
  //                           fit: BoxFit.cover,
  //                         ),
  //                       ),
  //                     ),
  //                     const SizedBox(height: 40),
  //                     Padding(
  //                       padding: const EdgeInsets.symmetric(horizontal: 16),
  //                       child: Align(alignment:Alignment.centerLeft,
  //                           child: const Text("Enter your verification code", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
  //                     ),
  //                     const SizedBox(height: 10),
  //                     Padding(
  //                       padding: const EdgeInsets.symmetric(horizontal: 16),
  //                       child: Text("We have sent the verification code to this number +91 $mobile", style: const TextStyle(color: AppColors.grey)),
  //                     ),
  //                     const SizedBox(height: 30),
  //                     Row(
  //                       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //                       children: List.generate(6, _otpBox),
  //                     ),
  //                     const SizedBox(height: 30),
  //                     TextButton(
  //                       onPressed: _secondsRemaining == 0
  //                           ? () {
  //                         _loginController.login(int.parse(mobile!), navigateToOtp: false);
  //                       }
  //                           : null,
  //                       child: Text(
  //                         _secondsRemaining > 0
  //                             ? "RESEND OTP IN $_secondsRemaining SECONDS"
  //                             : "Resend OTP",
  //                         style: TextStyle(
  //                           color: _secondsRemaining > 0
  //                               ? AppColors.grey
  //                               : AppColors.primary,
  //                           fontWeight: FontWeight.w500,
  //                         ),
  //                       ),
  //                     ),
  //
  //
  //                     const SizedBox(height: 60),
  //                     CustomButton(text: "VERIFY", isLoading: _otpVerificationController.isLoading.value,
  //                         radius: 100,
  //                         textSize: 14,
  //                         onTap: _otpVerificationController.isLoading.value ? null : _onVerifyPressed),
  //                     const SizedBox(height: 20), // Bottom spacing
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }
  final RxnString _otpError = RxnString();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final logoSize = screenWidth * 0.28;
    final headingFont = screenWidth * 0.045; // ~16-18
    final subTextFont = screenWidth * 0.031; // ~12-14
    final otpBoxSize = screenWidth * 0.11;   // ~40-45
    final buttonFont = screenWidth * 0.04;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: screenHeight - MediaQuery.of(context).padding.top - 30,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.extraLightestPrimary,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 0.5,
                            ),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back, color: AppColors.lighterPrimary),
                            onPressed: () => Get.back(),
                          ),
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.05),

                      // Logo
                      Container(
                        width: logoSize,
                        height: logoSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary, width: 2),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'lib/assets/images/logo.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.05),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Enter your verification code",
                            style: TextStyle(
                              fontSize: headingFont,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          "We have sent the verification code to this number +91 $mobile",
                          style: TextStyle(
                            color: AppColors.grey,
                            fontSize: subTextFont,
                          ),
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.04),

                      // OTP Boxes
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(6, (index) {
                          return SizedBox(
                            width: otpBoxSize,
                            height: otpBoxSize,
                            child: TextField(
                              controller: _controllers[index],
                              focusNode: _focusNodes[index],
                              keyboardType: TextInputType.number,
                              maxLength: 1,
                              textAlign: TextAlign.center,
                              textAlignVertical: TextAlignVertical.center,
                              style: TextStyle(
                                fontSize: screenWidth * 0.05,
                                fontWeight: FontWeight.bold,
                              ),
                              decoration: InputDecoration(
                                counterText: "",
                                contentPadding: EdgeInsets.zero,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(color: AppColors.primary),
                                ),
                              ),
                              onChanged: (value) {
                                if (_otpError.value != null) _otpError.value = null; // clear error
                                if (value.length == 1 && index < 5) {
                                  _focusNodes[index + 1].requestFocus();
                                } else if (value.isEmpty && index > 0) {
                                  _focusNodes[index - 1].requestFocus();
                                }
                              },

                            ),
                          );
                        }),
                      ),
                      Obx(() => _otpError.value != null
                          ? Padding(
                        padding: const EdgeInsets.only(top: 8,left: 16),
                        child: Align(alignment: Alignment.centerLeft,
                          child: Text(
                            _otpError.value!,
                            style: const TextStyle(
                              color: AppColors.alertRed,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      )
                          : const SizedBox.shrink()),

                      SizedBox(height: screenHeight * 0.04),

                      // Resend OTP
                      TextButton(
                        onPressed: _secondsRemaining == 0
                            ? () {
                          _loginController.login(int.parse(mobile!), navigateToOtp: false);
                        }
                            : null,
                        child: Text(
                          _secondsRemaining > 0
                              ? "Resend OTP in $_secondsRemaining second"
                              : "Resend OTP",
                          style: TextStyle(
                            color: _secondsRemaining > 0 ? AppColors.grey : AppColors.primary,
                            fontWeight: FontWeight.w500,
                            fontSize: subTextFont,
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.08),
                      // Verify Button
                      Obx(() => CustomButton(
                        text: "Verify",
                        isLoading: _otpVerificationController.isLoading.value,
                        radius: 100,
                        textSize: buttonFont,
                        onTap: _otpVerificationController.isLoading.value ? null : _onVerifyPressed,
                      )),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }


}

