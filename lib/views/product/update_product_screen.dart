import 'dart:io';
import 'package:billing_app/widgets/custom_image_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_colors.dart';
import '../../utils/helpers/item_unit_manager.dart';
import '../../utils/helpers/pick_image_util.dart';
import '../../viewmodels/get_category_controller.dart';
import '../../viewmodels/update_product_controller.dart';
import '../../widgets/custom_appBar.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_dropdown_field.dart';

class UpdateProductScreen extends StatefulWidget {
  final String? id;
  final String? categoryId;
  final String? name;
  final String? price;
  final String? unit;
  final String? image;

  const UpdateProductScreen({
    super.key,
    this.id,
    this.categoryId,
    this.name,
    this.price,
    this.unit,
    this.image,
  });

  @override
  State<UpdateProductScreen> createState() => _UpdateProductScreenState();
}

class _UpdateProductScreenState extends State<UpdateProductScreen> {
  final UpdateProductController _updateProductController = Get.put(UpdateProductController());
  final nameController = TextEditingController();
  final priceController = TextEditingController();

  final isCustomUnit = false.obs;
  final customUnitController = TextEditingController();

  final nameError = ''.obs;
  final priceError = ''.obs;
  final categoryError = ''.obs;
  final unitError = ''.obs;

  final selectedCategoryName = RxnString();
  final selectedUnit = RxnString('Piece');
  final imageFile = Rx<File?>(null);
  File? _imageFile;
  final picker = ImagePicker();
  final categoryController = Get.find<GetCategoryController>();
  final RxList<String> itemUnits = <String>[].obs;

  Map<String, String> get categoryMap => {
    for (var cat in categoryController.categoryList)
      cat.name ?? '': cat.id ?? ''
  };

  @override
  void initState() {
    super.initState();
    nameController.text = widget.name ?? '';
    priceController.text = widget.price ?? '';

    final selectedEntry = categoryMap.entries.firstWhere(
          (e) => e.value == widget.categoryId,
      orElse: () => const MapEntry('', ''),
    );
    if (selectedEntry.key.isNotEmpty) {
      selectedCategoryName.value = selectedEntry.key;
    }

    // Handle "Add Unit" and standard units
    if (widget.unit != null) {
      if (itemUnits.contains(widget.unit)) {
        selectedUnit.value = widget.unit;
      } else {
        selectedUnit.value = 'Add Unit';
        isCustomUnit.value = true;
        customUnitController.text = widget.unit!;
      }
    }
    loadItemUnits();
  }

  Future<void> loadItemUnits() async {
    final units = await ItemUnitManager.loadUnits();
    itemUnits.assignAll(units);
  }


  Future<void> handleSubmit() async {
    // Validation
    nameError.value =
    nameController.text.trim().isEmpty ? 'Please enter product name' : '';
    priceError.value =
    priceController.text.trim().isEmpty ? 'Please enter price' : '';
    unitError.value = selectedUnit.value == null
        ? 'Please select a unit'
        : (selectedUnit.value == 'Add Unit' && customUnitController.text.trim().isEmpty
        ? 'Please enter custom unit'
        : '');
    categoryError.value = selectedCategoryName.value == null
        ? 'Please select a category'
        : '';

    if (nameError.value.isEmpty &&
        priceError.value.isEmpty &&
        unitError.value.isEmpty &&
        categoryError.value.isEmpty) {
      final selectedCategoryId = categoryMap[selectedCategoryName.value] ?? '';
      final unitToSend = selectedUnit.value == 'Add Unit'
          ? customUnitController.text.trim()
          : selectedUnit.value!;
      final name = nameController.text.trim();
      String rawPrice = priceController.text.trim();
      String cleanedPrice = rawPrice.replaceAll(RegExp(r'[^\d.]'), '');
      print("Raw price: '$rawPrice', Numeric-only: '$cleanedPrice'");

      final price = double.tryParse(rawPrice) ?? 0;
      print("Final parsed price to send: $price");
      print("Product image path: ${_imageFile}");

      final isSuccess = await _updateProductController.updateProductcont(
          category: selectedCategoryId,
          name:name,
          price: price,
          unit:unitToSend,
          imageFile: _imageFile,
          itemId: widget.id!);
      if (isSuccess && context.mounted) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Update Product', showBack: true,onBack: (){ Navigator.of(context).pop();},),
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
                    _buildTextField("Name", "Name *", nameController, nameError),
                    const SizedBox(height: 8),
                    _buildTextField("Price", "Price *", priceController, priceError, isNumber: true),
                    const SizedBox(height: 8),



                  ],
                ),
              ),
            ),
            Obx(() => Padding(
              padding: const EdgeInsets.all(12.0),
              child: CustomButton(
                text: 'Update',
                onTap: handleSubmit,
                isLoading: _updateProductController.isLoading.value,
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return CustomImagePicker(
      label: 'Upload Product Image',
      localImageFile: _imageFile,
      networkImagePath: widget.image,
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
    return Obx(() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          inputFormatters: isNumber ? [FilteringTextInputFormatter.digitsOnly] : null,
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
    ));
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
            items: itemUnits,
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
            hintText: categoryMap.isEmpty ? "First add category" : hint,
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



