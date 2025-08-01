import 'dart:io';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:billing_app/constants/api_constants.dart';
import 'package:billing_app/constants/app_colors.dart';
import 'package:billing_app/models/responses/get_product_response.dart';
import 'package:billing_app/viewmodels/delete_category_controllar.dart';
import 'package:billing_app/viewmodels/delete_product_controllar.dart';
import 'package:billing_app/views/product/update_product_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/helpers/pick_image_util.dart';
import '../viewmodels/get_category_controller.dart';
import '../viewmodels/get_product_controller.dart';
import '../viewmodels/update_category_controller.dart';

class ProductTab extends StatelessWidget {
  final GetProductController productController;
  final DeleteProductControllar deleteProductControllar;

  const  ProductTab({Key? key, required this.productController, required this.deleteProductControllar}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoding = productController.isLoading.value;
      final productList = productController.productList;

      if(isLoding){
        return const Center(child: CircularProgressIndicator());
      }

      if (productList.isEmpty) {
        return const Center(child: Text("No products available.\nPlease add your first category.", style: TextStyle(fontSize: 12),));
      }

      return ListView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: productList.length,
        itemBuilder: (context, index) {
          final product = productList[index];
          return ProductCard(
            product: product,
            productController: productController,
            deleteProductControllar: deleteProductControllar,
          );
        },
      );
    });
  }
}

class ProductCard extends StatelessWidget {
  final product;
  final GetProductController productController;
  final DeleteProductControllar deleteProductControllar;

   ProductCard({
    Key? key,
    required this.product,
    required this.productController,
    required this.deleteProductControllar,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    /// Button
    return GestureDetector(
      onTap: () {
        print("Product image path: ${product.image}");
        Get.to(() => UpdateProductScreen(
          id: product.id,
          categoryId: product.categoryId,
          unit: product.unit,
          name: product.name,
          image: product.image,
          price: product.price?.toString(),
        ))?.then((value) {
          productController.getProductList();
        });
      },
      onLongPress: () {
        Get.defaultDialog(
          title: "Delete Product",
          middleText: "Are you sure you want to delete this product?",
          // textCancel: "Cancel",
          textConfirm: "Delete",
          confirmTextColor: Colors.white,
          buttonColor: Colors.red,
          onConfirm: () {
            Get.back(); // Close dialog
            deleteProductControllar.deleteProductCont(product.id).then((_) {
              productController.getProductList();
            });
          },
        );
      },
      child: Card(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: AppColors.borderGrey),
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                width: 60,
                height: 60,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(10)),
                  border: Border.all(color: AppColors.borderGrey),
                ),
                child: product.image != null
                    ? FadeInImage.assetNetwork(
                  placeholder: 'lib/assets/images/placeholder.png', // Make sure this asset exists
                  image: '${ApiConstants.ImageBaseUrl}/${product.image}',
                  fit: BoxFit.cover,
                  imageErrorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      'lib/assets/images/placeholder.png',
                      fit: BoxFit.cover,
                    );
                  },
                )
                    : Image.asset(
                  'lib/assets/images/placeholder.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AutoSizeText(
                      '${product.name ?? ''} (${product.unit ?? ''})',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1, // You can increase if needed
                      minFontSize: 8, // Minimum font size to shrink down to
                      stepGranularity: 0.5, // Smooth font size steps
                      wrapWords: true, // Allows wrapping mid-word if needed
                    ),
                    // Text(
                    //   '${product.name ?? ''} (${product.unit ?? ''})',
                    //   style: const TextStyle(
                    //     fontSize: 14,
                    //   ),
                    //   maxLines: 1,
                    // ),
                    const SizedBox(height: 2),
                    AutoSizeText(
                      '₹ ${product.price ?? '0'}',
                      style: const TextStyle(
                        fontSize: 14,
                          color: AppColors.confirmGreen
                      ),
                      maxLines: 1, // You can increase if needed
                      minFontSize: 8, // Minimum font size to shrink down to
                      stepGranularity: 0.5, // Smooth font size steps
                      wrapWords: true, // Allows wrapping mid-word if needed
                    ),
                    // Text(
                    //   '₹ ${product.price ?? '0'}',
                    //   style: TextStyle(
                    //     fontSize: 14,
                    //       color: AppColors.confirmGreen
                    //   ),
                    //   maxLines: 1,
                    // ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// CategoryTab Widget with editing capability
class CategoryTab extends StatefulWidget {
  final GetCategoryController getCategoryController;
  final DeleteCategoryControllar deleteCategoryControllar;

  const CategoryTab({Key? key, required this.getCategoryController,required this.deleteCategoryControllar}) : super(key: key);


  @override
  State<CategoryTab> createState() => _CategoryTabState();
}

class _CategoryTabState extends State<CategoryTab> {
  final UpdateCategoryController _updateCategoryController = Get.put(UpdateCategoryController());
  final Map<int, File?> _pickedImages = {};

  int editingIndex = -1;
  final Map<int, TextEditingController> _controllers = {};

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = widget.getCategoryController.isLoading.value;
      final categories = widget.getCategoryController.categoryList;

      if (isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      if (categories.isEmpty) {
        return const Center(child: Text("No categories available.\nPlease add your category.", style: TextStyle(fontSize: 12),));
      }

      return ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final isEditing = editingIndex == index;
          _controllers.putIfAbsent(
              index, () => TextEditingController(text: categories[index].name ?? ''));

          return Container(
            height: 44,
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.lighterGrey),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: isEditing
                      ? () async {
                    final pickedImage = await PickImageUtil.pickAndCompressImage(context);
                    if (pickedImage != null) {
                      setState(() {
                        _pickedImages[index] = pickedImage;
                      });
                    }
                  }
                      : null,
                  child: CircleAvatar(
                    radius: 15,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: _pickedImages[index] != null
                        ? FileImage(_pickedImages[index]!)
                        : (categories[index].image != null && categories[index].image!.isNotEmpty
                        ? NetworkImage('${ApiConstants.ImageBaseUrl}/${categories[index].image}')
                        : const AssetImage("assets/images/placeholder.png")) as ImageProvider,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: isEditing
                      ? TextField(
                    controller: _controllers[index],
                    autofocus: true,
                    style: const TextStyle(fontSize: 14),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  )
                      : Text(
                    categories[index].name != null
                        ? "${categories[index].name} (${categories[index].productCount ?? 0})"
                        : '',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (isEditing) ...[
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.alertRed, size: 18),
                    onPressed: () {
                      _controllers[index]?.text = categories[index].name ?? '';
                      setState(() {
                        editingIndex = -1;
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.check, color: AppColors.successGreen, size: 18),
                    onPressed: () async {
                      final newName = _controllers[index]?.text.trim() ?? '';
                      final imageFile = _pickedImages[index];
                      final oldName = categories[index].name ?? '';

                      if (newName.isNotEmpty &&(newName != oldName || imageFile != null)) {
                        final categoryId = categories[index].id!;
                        await _updateCategoryController.updateItemCategory(name: newName,imageFile: imageFile, categoryId: categoryId);
                        widget.getCategoryController.getItemCategory();
                      }
                      setState(() {
                        editingIndex = -1;
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: AppColors.alertRed, size: 18),
                    onPressed: () {
                      _showDeleteDialog(categories[index].id!, categories[index].name ?? '');
                    },
                  ),
                ] else
                  IconButton(
                    icon: const Icon(Icons.edit, size: 18, color: AppColors.black),
                    onPressed: () {
                      setState(() {
                        editingIndex = index;
                      });
                    },
                  ),
              ],
            ),
          );
        },
      );
    });
  }

  void _showDeleteDialog(String categoryId, String categoryName) {
    Get.defaultDialog(
      title: "Delete Category",
      middleText: "Are you sure you want to delete the category \"$categoryName\"?",
      textConfirm: "Delete",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () async {
        Get.back();
        await widget.deleteCategoryControllar.deleteCategoryCont(categoryId);
        widget.getCategoryController.getItemCategory();
        setState(() {
          editingIndex = -1;
        });
      },
    );
  }
}

