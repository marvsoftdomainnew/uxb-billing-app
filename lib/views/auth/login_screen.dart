import 'package:billing_app/constants/app_colors.dart';
import 'package:billing_app/viewmodels/login_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../widgets/custom_button.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final TextEditingController _phoneController = TextEditingController();
  final LoginController _loginController = Get.put(LoginController());
  final RxBool _agreed = false.obs;

  void _onLoginPressed() {
    final phone = _phoneController.text.trim();
    final error = _loginController.validatePhone(phone, _agreed.value);
    _loginController.errorText.value = error;

    if (error == null) {
      _loginController.login(int.parse(phone));
    }
  }

  static void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar("Error", "Could not launch URL");
    }
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     body: Container(
  //       width: double.infinity,
  //       decoration: const BoxDecoration(
  //         gradient: LinearGradient(
  //           colors: [
  //             AppColors.primary,
  //             AppColors.lighterPrimary,
  //             AppColors.extraLightestPrimary,
  //           ],
  //           begin: Alignment.topCenter,
  //         ),
  //       ),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: <Widget> [
  //           const SizedBox(height: 80),
  //           const Padding(
  //             padding: EdgeInsets.fromLTRB(20,20,20,80),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //               Text(
  //                 'Login',
  //                 style: TextStyle(color: Colors.white, fontSize: 40),
  //               ),
  //               const SizedBox(height: 10),
  //               Text(
  //                 'Welcome Back',
  //                 style: TextStyle(color: Colors.white70, fontSize: 18),
  //               ),
  //             ],)
  //
  //
  //           ),
  //
  //           Expanded(
  //             child: Container(
  //               width: double.infinity,
  //               decoration: const BoxDecoration(
  //                 color: AppColors.extraLightestPrimary,
  //                 borderRadius: BorderRadius.vertical(top: Radius.circular(50)),
  //               ),
  //               child: SingleChildScrollView(
  //                 padding: const EdgeInsets.all(20),
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.center,
  //                   children: <Widget>[
  //                     const SizedBox(height: 30),
  //                     // Logo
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
  //                     const SizedBox(height: 20),
  //
  //                     // Tagline
  //                     const Text(
  //                       "India's No.1 Business App",
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                         fontWeight: FontWeight.w500,
  //                       ),
  //                     ),
  //                     const SizedBox(height: 60),
  //                     // Phone input row
  //                     Row(
  //                       children: [
  //                         Container(
  //                           height: 55,
  //                           padding:
  //                           const EdgeInsets.symmetric(horizontal: 15),
  //                           decoration: BoxDecoration(
  //                             border: Border.all(color: AppColors.grey),
  //                             borderRadius: BorderRadius.circular(10),
  //                           ),
  //                           child: const Center(
  //                             child: Text(
  //                               "+91",
  //                               style: TextStyle(color: AppColors.black),
  //                             ),
  //                           ),
  //                         ),
  //                         const SizedBox(width: 10),
  //                         Expanded(
  //                           child: Container(
  //                             height: 55,
  //                             decoration: BoxDecoration(
  //                               border: Border.all(color: AppColors.grey),
  //                               borderRadius: BorderRadius.circular(10),
  //                             ),
  //                             padding:
  //                             const EdgeInsets.symmetric(horizontal: 15),
  //                             child: Center(
  //                               child: TextField(
  //                                 controller: _phoneController,
  //                                 keyboardType: TextInputType.number,
  //                                 maxLength: 10,
  //                                 decoration: const InputDecoration(
  //                                   border: InputBorder.none,
  //                                   counterText: "",
  //                                   hintText: "Enter phone number",
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //
  //                     // Error text
  //                     Obx(() {
  //                       final errorText = _loginController.errorText.value;
  //                       return errorText != null
  //                           ? Padding(
  //                         padding: const EdgeInsets.only(top: 10),
  //                         child: Align(
  //                           alignment: Alignment.centerLeft,
  //                           child: Text(
  //                             errorText,
  //                             style: const TextStyle(
  //                                 color: AppColors.alertRed),
  //                           ),
  //                         ),
  //                       )
  //                           : const SizedBox.shrink();
  //                     }),
  //
  //                     const SizedBox(height: 5),
  //
  //                     // Agreement checkbox
  //                     Obx(() {
  //                       return Row(
  //                         children: [
  //                           Checkbox(
  //                             value: _agreed.value,
  //                             onChanged: (value) {
  //                               _agreed.value = value ?? false;
  //                               if (_loginController.errorText.value ==
  //                                   "You must agree to the terms and condition") {
  //                                 _loginController.errorText.value = null;
  //                               }
  //                             },
  //                           ),
  //                           const Text("I agree to "),
  //                           GestureDetector(
  //                             onTap: () {
  //                               _launchURL("https://uxbill.com/terms-conditions");
  //                             },
  //                             child: const Text(
  //                               "Terms and Condition",
  //                               style: TextStyle(
  //                                 color: AppColors.primary,
  //                                 decoration: TextDecoration.underline,
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       );
  //                     }),
  //
  //                     const SizedBox(height: 40),
  //
  //                     // Login Button
  //                     CustomButton(text: "LOGIN", isLoading: _loginController.isLoading.value,
  //                         radius: 100,
  //                         textSize: 14,
  //                         onTap: _loginController.isLoading.value ? null : _onLoginPressed),
  //                     const SizedBox(height: 20),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final logoSize = screenWidth * 0.28; // 25% of width
    final headlineFont = screenWidth * 0.08; // around 30-35 for 360
    final subTitleFont = screenWidth * 0.045; // around 16
    final tagLineFont = screenWidth * 0.04; // 14-16
    final buttonFont = screenWidth * 0.04;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary,
              AppColors.lighterPrimary,
              AppColors.extraLightestPrimary,
            ],
            begin: Alignment.topCenter,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(height: screenHeight * 0.1),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, screenHeight * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Login',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: headlineFont,
                    ),
                  ),
                  Text(
                    'Welcome Back',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: subTitleFont,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.extraLightestPrimary,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(50)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      SizedBox(height: screenHeight * 0.03),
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
                      SizedBox(height: screenHeight * 0.025),

                      // Tagline
                      Text(
                        "India's No.1 Business App",
                        style: TextStyle(
                          fontSize: tagLineFont,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.07),

                      // Phone Input Row
                      Row(
                        children: [
                          Container(
                            height: 50,
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.grey),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Center(
                              child: Text(
                                "+91",
                                style: TextStyle(color: AppColors.black),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.grey),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 15),
                              child: Center(
                                child: TextField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.number,
                                  maxLength: 10,
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    counterText: "",
                                    hintText: "Enter phone number",
                                    hintStyle: TextStyle(fontSize: 14,color: AppColors.hintTextGrey)
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Error Text
                      Obx(() {
                        final errorText = _loginController.errorText.value;
                        return errorText != null
                            ? Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              errorText,
                              style: const TextStyle(
                                  color: AppColors.alertRed,fontSize: 12),
                            ),
                          ),
                        )
                            : const SizedBox.shrink();
                      }),

                      const SizedBox(height: 5),

                      // Agreement Checkbox
                      Obx(() {
                        return Row(
                          children: [
                            Checkbox(
                              value: _agreed.value,
                              onChanged: (value) {
                                _agreed.value = value ?? false;
                                if (_loginController.errorText.value ==
                                    "You must agree to the terms and condition") {
                                  _loginController.errorText.value = null;
                                }
                              },
                            ),
                            const Text("I agree to "),
                            GestureDetector(
                              onTap: () {
                                _launchURL("https://uxbill.com/terms-conditions");
                              },
                              child: const Text(
                                "Terms and Condition",
                                style: TextStyle(
                                  color: AppColors.primary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        );
                      }),

                      SizedBox(height: screenHeight * 0.06),

                      // Login Button
                      Obx(() => CustomButton(
                        text: "Login",
                        isLoading: _loginController.isLoading.value,
                        radius: 100,
                        textSize: buttonFont,
                        onTap: _loginController.isLoading.value
                            ? null
                            : _onLoginPressed,
                      ),),
                      SizedBox(height: screenHeight * 0.03),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}
