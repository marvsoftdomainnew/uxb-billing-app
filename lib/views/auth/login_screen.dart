import 'package:billing_app/constants/app_colors.dart';
import 'package:billing_app/roots/routes.dart';
import 'package:billing_app/viewmodels/login_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

void main() {
  runApp(const MaterialApp(home: LoginScreen()));
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final LoginController _loginController = Get.put(LoginController());
  bool _agreed = false;
  String? _errorText;

  void _onLoginPressed() {
    String phone = _phoneController.text.trim();

    setState(() {
      _errorText = null; // Reset previous error
      if (phone.isEmpty) {
        _errorText = "Please enter phone number";
      } else if (phone.length != 10 || !RegExp(r'^[0-9]+$').hasMatch(phone)) {
        _errorText = "Enter a valid 10-digit number";
      } else if (!_agreed) {
        _errorText = "You must agree to the terms and condition";
      }
    });

    if (_errorText == null) {
      _loginController.login(int.parse(phone));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const Icon(
                    Icons.business,
                    size: 100,
                    color: Colors.deepPurple,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "India's No.1 Business App",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Container(
                        height: 60,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(
                          child: Text(
                            "+91",
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          height: 60,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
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
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_errorText != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _errorText!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Checkbox(
                        value: _agreed,
                        onChanged: (value) {
                          setState(() {
                            _agreed = value ?? false;
                            if (_errorText ==
                                "You must agree to the terms and condition") {
                              _errorText = null;
                            }
                          });
                        },
                      ),
                      const Text("I agree to "),
                      GestureDetector(
                        onTap: () {
                          // Handle terms tap
                        },
                        child: const Text(
                          "Terms and Condition",
                          style: TextStyle(
                            color: Colors.deepPurple,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: Obx(() {
                      return OutlinedButton(
                        onPressed: _loginController.isLoading.value ? null : _onLoginPressed,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.deepPurple),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: _loginController.isLoading.value
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.deepPurple,
                          ),
                        )
                            : const Text(
                          "LOGIN",
                          style: TextStyle(
                            color: Colors.deepPurple,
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
      ),
    );
  }
}
