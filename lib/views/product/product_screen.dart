import 'package:billing_app/roots/routes.dart';
import 'package:billing_app/viewmodels/delete_category_controllar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../constants/app_colors.dart';
import '../../viewmodels/delete_product_controllar.dart';
import '../../viewmodels/get_category_controller.dart';
import '../../viewmodels/get_product_controller.dart';
import '../../widgets/custom_floating_button.dart';
import '../../widgets/tab_bar_view_widget.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();

  final GetProductController _getProductController = Get.put(GetProductController());
  final GetCategoryController _getCategoryController = Get.put(GetCategoryController());
  final DeleteProductControllar _deleteProductControllar = Get.put(DeleteProductControllar());
  final DeleteCategoryControllar _deleteCategoryControllar = Get.put(DeleteCategoryControllar());


  late TabController _tabController;
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _getProductController.getProductList();
    _getCategoryController.getItemCategory();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.animation!.addListener(() {
      final newIndex = _tabController.animation!.value.round();
      if (newIndex != _selectedTabIndex) {
        setState(() {
          _selectedTabIndex = newIndex;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              TabBar(
                controller: _tabController,
                onTap: (index) {
                  setState(() {
                    _selectedTabIndex = index;
                  });
                },
                indicatorSize: TabBarIndicatorSize.tab,
                indicatorPadding: const EdgeInsets.symmetric(vertical: 0),
                indicator: const BoxDecoration(
                  color: AppColors.primary,
                ),
                tabs: const [
                  Tab(text: "Products"),
                  Tab(text: "Categories"),
                ],
                labelColor: AppColors.white,
                unselectedLabelColor: AppColors.primary,
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    ProductTab(productController: _getProductController,deleteProductControllar: _deleteProductControllar,),
                    CategoryTab(getCategoryController: _getCategoryController, deleteCategoryControllar:_deleteCategoryControllar),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 15,
            right: 16,
            child: CustomFloatingButton(
              label: _selectedTabIndex == 0 ? "New Item" : "New Category",
              iconSize: MediaQuery.of(context).size.width * 0.05,
              textSize: MediaQuery.of(context).size.width * 0.035,
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.of(context).size.width * 0.04,
                vertical: MediaQuery.of(context).size.width * 0.035,
              ),
              onTap: () {
                if (_selectedTabIndex == 0) {
                  Get.toNamed(AppRoutes.addProduct)?.then((value) {
                    _getProductController.getProductList();
                  });
                } else {
                  Get.toNamed(AppRoutes.addCategory)?.then((value) {
                    _getCategoryController.getItemCategory();
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}