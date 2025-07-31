import 'dart:io';
import 'package:billing_app/utils/helpers/pick_image_util.dart';
import 'package:billing_app/viewmodels/get_category_controller.dart';
import 'package:billing_app/widgets/custom_appBar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import '../../constants/app_colors.dart';
import '../../utils/helpers/item_unit_manager.dart';
import '../../viewmodels/add_product_controller.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_dropdown_field.dart';
import '../../widgets/custom_image_picker.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final AddProductController _addProductController = Get.put(
    AddProductController(),
  );
  final GetCategoryController categoryController = Get.put(
    GetCategoryController(),
  );

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final gstController = TextEditingController();
  final discountController = TextEditingController();

  final nameError = ''.obs;
  final priceError = ''.obs;
  final categoryError = ''.obs;
  final selectedCategoryName = RxnString();
  final Map<String, String> categoryMap = {};
  File? _imageFile;
  final picker = ImagePicker();
  final RxList<String> itemUnits = <String>[].obs;
  final customUnitController = TextEditingController();
  final isCustomUnit = false.obs;
  final selectedUnit = RxnString();
  final unitError = ''.obs;

  @override
  void initState() {
    super.initState();
    fetchCategories();
    loadItemUnits();
  }

  Future<void> fetchCategories() async {
    await categoryController.getItemCategory();
    if (categoryController.categoryList.isNotEmpty) {
      for (var category in categoryController.categoryList) {
        categoryMap[category.name ?? ''] = category.id ?? '';
      }
    }
  }
  Future<void> loadItemUnits() async {
    final units = await ItemUnitManager.loadUnits();
    itemUnits.assignAll(units);
  }

  bool validateFields() {
    nameError.value =
        nameController.text.trim().isEmpty ? 'Please enter product name' : '';
    priceError.value =
        priceController.text.trim().isEmpty ? 'Please enter price' : '';
    unitError.value = selectedUnit.value == null
        ? 'Please select a unit'
        : (selectedUnit.value == 'Add Unit' && customUnitController.text.trim().isEmpty
        ? 'Please enter custom unit'
        : '');
    categoryError.value =

        selectedCategoryName.value == null ? 'Please select a category' : '';


    return nameError.value.isEmpty &&
        priceError.value.isEmpty &&
        unitError.value.isEmpty &&
        categoryError.value.isEmpty;
  }

  Future<void> handleSubmit() async {
    if (!validateFields()) return;

    final selectedId = categoryMap[selectedCategoryName.value];
    if (selectedId == null || selectedId.isEmpty) {
      categoryError.value = 'Invalid category selected';
      return;
    }
    final unitToSend = selectedUnit.value == 'Add Unit'
        ? customUnitController.text.trim()
        : selectedUnit.value!;
    final isSuccess = await _addProductController.addItemProduct(
      category: selectedId,
      name: nameController.text.trim(),
      price: int.tryParse(priceController.text.trim()) ?? 0,
      unit:unitToSend,
      imageFile: _imageFile,
    );

    if (isSuccess && context.mounted) {
      Future.delayed(const Duration(milliseconds: 500), () {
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
      appBar: CustomAppBar(
        title: 'Add Product',
        showBack: true,
        onBack: () => Navigator.of(context).pop(),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildImagePicker(),
                    const SizedBox(height: 8),
                    _buildUnitField(),
                    const SizedBox(height: 8),
                    _buildCategoryDropdownField("Category", "Select Category"),
                    const SizedBox(height: 8),
                    _buildTextField("Name", "Name *", nameController, nameError,),
                    const SizedBox(height: 8),
                    _buildTextField("Price", "Price *", priceController, priceError, isNumber: true,),

                  ],
                ),
              ),
            ),
            Obx(() => Padding(
              padding: const EdgeInsets.all(12.0),
              child: CustomButton(
                  text: 'Save',
                  radius: 100,
                  onTap: handleSubmit,
                textSize: buttonFont,
                  isLoading: _addProductController.isLoading.value,
                ),
            ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _buildImagePicker() {
  //   return GestureDetector(
  //     onTap: _pickImage,
  //     child: Container(
  //       height: 150,
  //       width: double.infinity,
  //       decoration: BoxDecoration(
  //         border: Border.all(color: AppColors.lightGrey),
  //         borderRadius: BorderRadius.circular(8),
  //       ),
  //       child:
  //           _imageFile == null
  //               ? Column(
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: const [
  //                   Icon(
  //                     Icons.cloud_upload,
  //                     color: AppColors.primary,
  //                     size: 28,
  //                   ),
  //                   SizedBox(height: 6),
  //                   Text(
  //                     "Upload Product Image",
  //                     style: TextStyle(color: AppColors.primary),
  //                   ),
  //               const SizedBox(height: 4),
  //               const Text(
  //                 "Please avoid uploading images larger than 2MB",
  //                 style: TextStyle(
  //                   fontSize: 12,
  //                   color: Colors.redAccent,
  //                 ),)
  //                 ],
  //               )
  //               : ClipRRect(
  //                 borderRadius: BorderRadius.circular(8),
  //                 child: Image.file(
  //                   _imageFile!,
  //                   fit: BoxFit.cover,
  //                   width: double.infinity,
  //                 ),
  //               ),
  //     ),
  //   );
  // }
  Widget _buildImagePicker() {
    return CustomImagePicker(
      label: 'Upload Product Image',
      localImageFile: _imageFile,
      onImagePicked: (file) {
        setState(() {
          _imageFile = file;
        });
      },
    );
  }

  Widget _buildTextField(
    String label,
    String hint,
    TextEditingController controller,
    RxString error, {
    bool isNumber = false,
  }) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 5),
          TextField(
            controller: controller,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: AppColors.hintTextGrey),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.lightGrey),
              ),
            ),
          ),
          if (error.value.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 8),
              child: Text(
                error.value,
                style: const TextStyle(color: AppColors.alertRed, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUnitField() {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Item Unit", style: TextStyle(fontSize: 16)),
          const SizedBox(height: 5),
          CustomDropdownField(
            hintText: itemUnits.isEmpty ? "No items available" : "Select Unit",
            selectedValue: selectedUnit,
            items: itemUnits.toList(),
            errorText: unitError,
            onChanged: (value) {
              selectedUnit.value = value;
              isCustomUnit.value = value == "Add Unit";
            },
          ),
          if (isCustomUnit.value) ...[
            const SizedBox(height: 8),
            TextField(
              controller: customUnitController,
              decoration: InputDecoration(
                hintText: "Enter custom unit",
                hintStyle: const TextStyle(color: AppColors.hintTextGrey),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.lightGrey),
                ),
              ),
            )
          ],
          if (unitError.value.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 8),
              child: Text(
                unitError.value,
                style: const TextStyle(color: AppColors.alertRed, fontSize: 12),
              ),
            ),
        ],
      );
    });
  }

  Widget _buildCategoryDropdownField(String label, String hint) {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 5),
          CustomDropdownField(
            hintText:
                categoryController.categoryList.isEmpty
                    ? "First add category"
                    : hint,
            selectedValue: selectedCategoryName,
            items: categoryMap.keys.toList(),
            errorText: categoryError,
            onChanged: (value) => selectedCategoryName.value = value,
          ),
          if (categoryError.value.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 8),
              child: Text(
                categoryError.value,
                style: const TextStyle(color: AppColors.alertRed, fontSize: 12),
              ),
            ),
        ],
      );
    });
  }
}
