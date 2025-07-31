import 'dart:io';
import 'package:billing_app/constants/app_colors.dart';
import 'package:billing_app/widgets/custom_appBar.dart';
import 'package:billing_app/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../viewmodels/add_category_controller.dart';
import '../../widgets/custom_image_picker.dart';

class AddCategoryScreen extends StatefulWidget {
  AddCategoryScreen({super.key});

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {

  final TextEditingController _controller = TextEditingController();
  final AddCategoryController _addCategoryController = Get.put(AddCategoryController());
  final RxString errorMessage = ''.obs;
  File? _imageFile;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonFont = screenWidth * 0.04;
    return Scaffold(
      appBar: CustomAppBar(title: "Add Category", showBack: true,onBack: () => Navigator.of(context).pop(),),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 50,),
                  const Text(
                    'Create New Item Category',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 30),
                  _buildImagePicker(),
                  const SizedBox(height: 15),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: const Text(
                      'Category name:',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "Category name",
                      hintStyle: const TextStyle(
                        color: AppColors.hintTextGrey,
                        fontSize: 14,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: AppColors.grey,
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1,
                        ),
                      ),
                    ),
                  ),

                  Obx(() => errorMessage.value.isEmpty
                      ? const SizedBox.shrink()
                      : Padding(
                    padding: const EdgeInsets.only(top: 6,),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        errorMessage.value,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  )),
                ],
              ),
            )),
            Obx(() {
              return Padding(
                  padding: EdgeInsets.only(
                  bottom: 16+MediaQuery.of(context).padding.bottom,
                  left: 20,right: 20),
                child: CustomButton(
                  textSize: buttonFont,
                  radius: 100,
                  text: 'Save Category',
                  onTap: () async {
                    final name = _controller.text.trim();
                    if (name.isEmpty) {
                      errorMessage.value = "Please enter category name";
                    } else {
                      errorMessage.value = '';
                      final isSuccess = await _addCategoryController.addItemCategory(
                        name: name,
                        imageFile: _imageFile,
                      );;
                      if (isSuccess && context.mounted) {
                        Future.delayed(const Duration(milliseconds: 500), () {
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        });
                      }
                    }
                  },
                  isLoading: _addCategoryController.isLoading.value,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
  Widget _buildImagePicker() {
    return CustomImagePicker(
      label: 'Upload Category Image',
      localImageFile: _imageFile,
      onImagePicked: (file) {
        setState(() {
          _imageFile = file;
        });
      },
    );
  }
}

