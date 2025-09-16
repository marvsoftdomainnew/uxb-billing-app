import 'dart:io';
import 'package:uxb/constants/app_colors.dart';
import 'package:uxb/roots/routes.dart';
import 'package:uxb/widgets/custom_appBar.dart';
import 'package:uxb/widgets/custom_button.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../../utils/snackbar_util.dart';
import '../../viewmodels/update_profile_controller.dart';
import '../../widgets/custom_image_picker.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final UpdateProfileController _updateProfileController = Get.put(UpdateProfileController());
  final _formKey = GlobalKey<FormState>();
  final picker = ImagePicker();
  File? _shopImage;
  File? _logoImage;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _gstController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final imagePickerHeight = screenHeight * 0.12;
    final fieldFontSize = screenWidth * 0.034;
    final iconSize = screenWidth * 0.05;
    final buttonFont = screenWidth * 0.04;

    return Scaffold(
      appBar: CustomAppBar(title: "Complete your profile"),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildImagePicker(
                              height:imagePickerHeight,
                              label: "Shop Image",
                              imageSize: 24,
                              file: _shopImage,
                              onPicked: (f) => _shopImage = f,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildImagePicker(
                              height:imagePickerHeight,
                              imageSize: 24,
                              label: "Business Logo",
                              file: _logoImage,
                              onPicked: (f) => _logoImage = f,
                            ),
                          ),
                        ],
                      ),

                      _buildTextField("Name", _nameController,
                          validator: _requiredValidator,
                          icon: Icons.person,
                          fontSize: fieldFontSize,
                          iconSize: iconSize),
                      _buildTextField("Business Name", _businessNameController,
                          icon: Icons.store,
                          fontSize: fieldFontSize,
                          validator: _bussinesValidator,
                          iconSize: iconSize),
                      _buildTextField("Email", _emailController,
                          keyboardType: TextInputType.emailAddress,
                          icon: Icons.email,
                          // validator: _emailValidator,
                          fontSize: fieldFontSize,
                          iconSize: iconSize),
                      _buildTextField("GST Number", _gstController,
                          icon: Icons.numbers,
                          maxLength: 15,
                          // validator: _gstValidator,
                          fontSize: fieldFontSize,
                          iconSize: iconSize),
                      _buildTextField("City", _cityController,
                          validator: _requiredValidator,
                          icon: Icons.location_city,
                          fontSize: fieldFontSize,
                          iconSize: iconSize),
                      _buildTextField("Pincode", _pincodeController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          icon: Icons.pin_drop,
                          validator: _pincodeValidator,
                          fontSize: fieldFontSize,
                          iconSize: iconSize),
                      _buildTextField("Address", _addressController,
                          maxLines: 5,
                          validator: _requiredValidator,
                          fixedHeight: screenHeight * 0.13,
                          icon: Icons.home,
                          fontSize: fieldFontSize,
                          iconSize: iconSize),
                    ],
                  ),
                ),
              ),
            ),

            // Submit button
            Obx(() => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: CustomButton(
                text: "Submit",
                radius: 100,
                textSize: buttonFont,
                isLoading: _updateProfileController.isLoading.value,
                onTap: _submit,
              ),
            )),
          ],
        ),
      ),
    );
  }


  Widget _buildTextField(
      String label,
      TextEditingController controller, {
        TextInputType keyboardType = TextInputType.text,
        int maxLines = 1,
        double? fixedHeight,
        String? Function(String?)? validator,
        IconData? icon,
        int? maxLength,
        double? fontSize,
        double? iconSize,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: SizedBox(
        height: fixedHeight,
        child: TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          maxLength: maxLength,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(
              color: AppColors.hintTextGrey,
              fontSize: fontSize,
            ),
            prefixIcon: icon != null
                ? Icon(icon, color: AppColors.primary, size: iconSize)
                : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.grey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.primary, width: 1.5),
              ),
            alignLabelWithHint: true,
              counterText: ""
          ),
          style: TextStyle(fontSize: fontSize),
          validator: validator,
        ),
      ),
    );
  }

  Widget _buildImagePicker({
    required String label,
    required File? file,
    required Function(File) onPicked,
    required double imageSize, required double height,
  }) {
    return CustomImagePicker(
      height: height,
      label: label,
      imageSize: imageSize,
      fontLabelSize:10,
      fontTextSize:8,
      localImageFile: file,
      onImagePicked: (pickedFile) {
        setState(() {
          onPicked(pickedFile);
        });
      },
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }
  String? _bussinesValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  String? _gstValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'GST number is required';
    } else if (value.trim().length != 15) {
      return 'GST number must be exactly 15 characters';
    }
    return null;
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    } else if (!value.trim().endsWith('@gmail.com')) {
      return 'Only @gmail.com email is allowed';
    } else if (!GetUtils.isEmail(value.trim())) {
      return 'Enter a valid email';
    }
    return null;
  }

  String? _pincodeValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Pincode is required';
    } else if (!RegExp(r'^\d{6}$').hasMatch(value.trim())) {
      return 'Pincode must be exactly 6 digits';
    }
    return null;
  }

  void _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      _updateProfileController.updateProfile(
        name: _nameController.text.trim(),
        businessName: _businessNameController.text.trim(),
        email: _emailController.text.trim(),
        gst: _gstController.text.trim(),
        city: _cityController.text.trim(),
        pincode: _pincodeController.text.trim(),
        address: _addressController.text.trim(),
        imageFile: _shopImage,
        logoFile: _logoImage,
        fromEditProfile: false
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _businessNameController.dispose();
    _emailController.dispose();
    _gstController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}
