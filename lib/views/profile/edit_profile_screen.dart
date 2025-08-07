import 'dart:io';
import 'package:billing_app/widgets/custom_appBar.dart';
import 'package:billing_app/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/responses/get_profile_response.dart';
import '../../viewmodels/update_profile_controller.dart';
import '../../widgets/custom_image_picker.dart';

class EditProfileScreen extends StatefulWidget {
  final UserProfileData profileData;

  const EditProfileScreen({super.key, required this.profileData});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final UpdateProfileController _updateProfileController = Get.put(UpdateProfileController(),);

  late final TextEditingController nameController;
  late final TextEditingController businessNameController;
  late final TextEditingController phoneController;
  late final TextEditingController emailController;
  late final TextEditingController cityController;
  late final TextEditingController pincodeController;
  late final TextEditingController gstController;
  late final TextEditingController addressController;
  File? _imageFile;
  File? _logoFile;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.profileData.name);
    businessNameController = TextEditingController(text: widget.profileData.businessName);
    phoneController = TextEditingController(text: widget.profileData.mobile);
    emailController = TextEditingController(text: widget.profileData.email);
    cityController = TextEditingController(text: widget.profileData.city);
    pincodeController = TextEditingController(text: widget.profileData.pincode);
    gstController = TextEditingController(text: widget.profileData.gst);
    addressController = TextEditingController(text: widget.profileData.address);
  }

  @override
  void dispose() {
    nameController.dispose();
    businessNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    cityController.dispose();
    pincodeController.dispose();
    gstController.dispose();
    addressController.dispose();
    super.dispose();
  }

  void _saveProfile() async {
    final isSuccess = await _updateProfileController.updateProfile(
      name: nameController.text.trim(),
      businessName: businessNameController.text.trim(),
      email: emailController.text.trim(),
      gst: gstController.text.trim(),
      city: cityController.text.trim(),
      pincode: pincodeController.text.trim(),
      address: addressController.text.trim(),
      imageFile: _imageFile,
      logoFile: _logoFile,
        fromEditProfile: true
    );

    if (isSuccess && context.mounted) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonFont = screenWidth * 0.04;
    return Scaffold(
      appBar: CustomAppBar(title: 'Edit Profile',showBack: true,onBack: () => Navigator.of(context).pop(),),
      body: SafeArea(
        child: Column(
            children: [
              Expanded(child: SingleChildScrollView( padding: const EdgeInsets.all(16.0),
                child: Column(children: [
                  Align(alignment:Alignment.centerLeft, child: Text("Shop Image")),
                  const SizedBox(height: 4),
                  _buildImagePicker(
                    label: 'Upload Shop Image',
                    file: _imageFile,
                    networkImagePath: widget.profileData.image,
                    onPicked: (file) => setState(() => _imageFile = file),
                  ),
                  const SizedBox(height: 8),
                  Align(alignment:Alignment.centerLeft, child: Text("Logo Image")),
                  const SizedBox(height: 4),
                  _buildImagePicker(
                    label: 'Upload Logo Image',
                    file: _logoFile,
                    networkImagePath: widget.profileData.logo,
                    onPicked: (file) => setState(() => _logoFile = file),
                  ),
                  const SizedBox(height: 8),
                  _buildTextField("Business Name", businessNameController),
                  _buildTextField("Name", nameController),
                  _buildTextField("Phone", phoneController, enabled: false),
                  _buildTextField("Email", emailController),
                  _buildTextField("City", cityController),
                  _buildTextField("Pincode", pincodeController),
                  _buildTextField("GST", gstController),
                  _buildTextField("Address", addressController, maxLines: 3),
                  const SizedBox(height: 20),
                  Obx(()=>CustomButton(text: 'Save Changes',isLoading:_updateProfileController.isLoading.value,radius: 100, textSize: buttonFont, onTap: _saveProfile))
                ],),))
            ],
        ),
      ),
    );
  }
  Widget _buildImagePicker({
    required String label,
    required File? file,
    required Function(File file) onPicked,
    String? networkImagePath,
  }) {
    return CustomImagePicker(
      label: label,
      localImageFile: file,
      networkImagePath: networkImagePath,
      onImagePicked: onPicked,
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {bool enabled = true, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        enabled: enabled,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
