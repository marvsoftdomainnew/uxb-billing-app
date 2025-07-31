import 'dart:io';
import 'package:billing_app/constants/app_colors.dart';
import 'package:billing_app/roots/routes.dart';
import 'package:billing_app/widgets/custom_appBar.dart';
import 'package:billing_app/widgets/custom_button.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../viewmodels/update_profile_controller.dart';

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


  // Widget _buildImagePicker(String label, File? imageFile, VoidCallback onTap) {
  //   return GestureDetector(
  //     onTap: onTap,
  //     child: Container(
  //       height: 150,
  //       width: double.infinity,
  //       margin: const EdgeInsets.only(bottom: 12),
  //       decoration: BoxDecoration(
  //         border: Border.all(color: AppColors.lightGrey),
  //         borderRadius: BorderRadius.circular(8),
  //       ),
  //       child: imageFile == null
  //           ? Column(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           Icon(Icons.cloud_upload, color: AppColors.primary, size: 28),
  //           SizedBox(height: 6),
  //           Text("Upload ${label}", style: TextStyle(color: AppColors.primary)),
  //           SizedBox(height: 4),
  //           Padding(
  //             padding: EdgeInsets.all(5),
  //             child: Text(
  //               "Please avoid images larger than 2MB",
  //               textAlign: TextAlign.center,
  //               style: TextStyle(fontSize: 10, color: Colors.redAccent),
  //             ),
  //           ),
  //
  //         ],
  //       )
  //           : ClipRRect(
  //         borderRadius: BorderRadius.circular(8),
  //         child: Image.file(
  //           imageFile,
  //           fit: BoxFit.cover,
  //           width: double.infinity,
  //         ),
  //       ),
  //     ),
  //   );
  // }
  Widget _buildImagePicker(String label, File? imageFile, VoidCallback onTap, {double? height}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height ?? 150,
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.lightGrey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: imageFile == null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_upload, color: AppColors.primary, size: 24),
            SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text("Upload $label", style: TextStyle(color: AppColors.primary,fontSize: 10)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Text(
                "Please avoid images larger than 2MB",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 8,),
              ),
            ),
          ],
        )
            : ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            imageFile,
            fit: BoxFit.cover,
            width: double.infinity,
          ),
        ),
      ),
    );
  }


  Future<void> _pickImage({required bool isShopImage}) async {
    final pickedFile = await showDialog<XFile?>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Upload Image"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Take a picture'),
                  onTap:
                      () async => Navigator.pop(
                        context,
                        await picker.pickImage(source: ImageSource.camera),
                      ),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Pick from gallery'),
                  onTap:
                      () async => Navigator.pop(
                        context,
                        await picker.pickImage(source: ImageSource.gallery),
                      ),
                ),
              ],
            ),
          ),
    );

    if (pickedFile != null) {
      File file = File(pickedFile.path);
      final compressedFile = await _compressImage(file);

      if (compressedFile != null) {
        setState(() {
          if (isShopImage) {
            _shopImage = compressedFile;
          } else {
            _logoImage = compressedFile;
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to compress image.")),
        );
      }
    }
  }

  Future<File?> _compressImage(File file) async {
    final dir = await getTemporaryDirectory();
    final targetPath = path.join(
      dir.path,
      "compressed_${DateTime.now().millisecondsSinceEpoch}.jpg",
    );

    XFile? xResult = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 70,
      minWidth: 800,
      minHeight: 800,
      format: CompressFormat.jpeg,
    );

    File? result = xResult != null ? File(xResult.path) : null;

    if (result != null && await result.length() <= 300 * 1024) {
      return result;
    }

    int quality = 60;
    while (result != null &&
        await result.length() > 300 * 1024 &&
        quality > 10) {
      xResult = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: quality,
        minWidth: 800,
        minHeight: 800,
        format: CompressFormat.jpeg,
      );
      result = xResult != null ? File(xResult.path) : null;
      quality -= 10;
    }

    return result;
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     appBar: CustomAppBar(title: "Complete your profile"),
  //     body: SafeArea(
  //       child: Column(
  //         children: [
  //           Expanded(
  //             child: SingleChildScrollView(
  //               padding: const EdgeInsets.all(16.0),
  //               child: Form(
  //                 key: _formKey,
  //                 child: Column(
  //                   children: [
  //                     Row(
  //                       children: [
  //                         Expanded(
  //                           child: _buildImagePicker("Shop Image", _shopImage, () => _pickImage(isShopImage: true)),
  //                         ),
  //                         SizedBox(width: 10,),
  //                         Expanded(
  //                           child: _buildImagePicker("Business Logo", _logoImage, () => _pickImage(isShopImage: false)),
  //                         ),
  //                       ],
  //                     ),
  //                     _buildTextField(
  //                       "Name",
  //                       _nameController,
  //                       validator: _requiredValidator,
  //                       icon: Icons.person,
  //                     ),
  //                     _buildTextField(
  //                       "Business Name",
  //                       _businessNameController,
  //                       validator: _bussinesValidator,
  //                       icon: Icons.store,
  //                     ),
  //                     _buildTextField(
  //                       "Email",
  //                       _emailController,
  //                       keyboardType: TextInputType.emailAddress,
  //                       icon: Icons.email,
  //                       // validator: _emailValidator,
  //                     ),
  //                     _buildTextField(
  //                       "GST Number",
  //                       _gstController,
  //                       icon: Icons.numbers,
  //                       maxLength: 15,
  //                       // validator: _gstValidator,
  //                     ),
  //                     _buildTextField(
  //                       "City",
  //                       _cityController,
  //                       validator: _requiredValidator,
  //                       icon: Icons.location_city,
  //                     ),
  //                     _buildTextField(
  //                       "Pincode",
  //                       _pincodeController,
  //                       keyboardType: TextInputType.number,
  //                       maxLength: 6,
  //                       icon: Icons.pin_drop,
  //                       validator: _pincodeValidator,
  //                     ),
  //                     _buildTextField(
  //                       "Address",
  //                       _addressController,
  //                       maxLines: 5,
  //                       validator: _requiredValidator,
  //                       fixedHeight: 100,
  //                       icon: Icons.home,
  //                     ),
  //                     const SizedBox(height: 20),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           ),
  //           Obx(
  //             () => Padding(
  //               padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
  //               child: CustomButton(
  //                 text: "Submit",
  //                 isLoading: _updateProfileController.isLoading.value,
  //                 onTap: _submit,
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
                      // Image pickers
                      Row(
                        children: [
                          Expanded(
                            child: _buildImagePicker(
                              "Shop Image",
                              _shopImage,
                                  () => _pickImage(isShopImage: true),
                              height: imagePickerHeight,
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: _buildImagePicker(
                              "Business Logo",
                              _logoImage,
                                  () => _pickImage(isShopImage: false),
                              height: imagePickerHeight,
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
                          iconSize: iconSize),
                      _buildTextField("Email", _emailController,
                          keyboardType: TextInputType.emailAddress,
                          icon: Icons.email,
                          validator: _emailValidator,
                          fontSize: fieldFontSize,
                          iconSize: iconSize),
                      _buildTextField("GST Number", _gstController,
                          icon: Icons.numbers,
                          maxLength: 15,
                          validator: _gstValidator,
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


  // Widget _buildTextField(
  //   String label,
  //   TextEditingController controller, {
  //   TextInputType keyboardType = TextInputType.text,
  //   int maxLines = 1,
  //   double? fixedHeight,
  //   String? Function(String?)? validator,
  //   IconData? icon,
  //   int? maxLength,
  // }) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(vertical: 8.0),
  //     child: SizedBox(
  //       height: fixedHeight,
  //       child: TextFormField(
  //         controller: controller,
  //         keyboardType: keyboardType,
  //         maxLines: maxLines,
  //         maxLength: maxLength,
  //         decoration: InputDecoration(
  //           labelText: label,
  //           labelStyle: TextStyle(color: AppColors.hintTextGrey),
  //           prefixIcon:
  //               icon != null ? Icon(icon, color: AppColors.primary) : null,
  //           border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
  //           alignLabelWithHint: true,
  //         ),
  //         validator: validator,
  //       ),
  //     ),
  //   );
  // }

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
