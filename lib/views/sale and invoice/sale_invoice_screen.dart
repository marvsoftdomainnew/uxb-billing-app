import 'package:uxb/roots/routes.dart';
import 'package:uxb/viewmodels/get_product_controller.dart';
import 'package:uxb/services/printer_service.dart';
import 'package:uxb/views/sale%20and%20invoice/widgets/product_card.dart';
import 'package:uxb/widgets/custom_appBar.dart';
import 'package:uxb/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_keys.dart';
import '../../models/responses/get_category_response.dart';
import '../../models/responses/get_product_response.dart';
import '../../services/sharedpreferences_service.dart';
import '../../utils/network_utils.dart';
import '../../viewmodels/create_order_controller.dart';
import '../../viewmodels/selected_index_controller.dart';
import '../../viewmodels/get_category_controller.dart';
import '../../viewmodels/payment_method_controller.dart';

class SaleInvoiceScreen extends StatefulWidget {
  const SaleInvoiceScreen({super.key});

  @override
  State<SaleInvoiceScreen> createState() => _SaleInvoiceScreenState();
}

class _SaleInvoiceScreenState extends State<SaleInvoiceScreen> {
  Map<int, double> itemOffsets = {};
  final GetCategoryController _getCategoryController = Get.put(GetCategoryController(),);
  final GetProductController _getProductController = Get.put(GetProductController(),);
  final SelectedIndexController _selectedIndexController = Get.put(SelectedIndexController(),);
  final CreateOrderController _createOrderController = Get.put(CreateOrderController(),);
  final PaymentMethodController _paymentMethodController = Get.put(PaymentMethodController());

  final ScrollController _scrollController = ScrollController();
  bool _isCategoryTapped = false;

  int selectedIndex = 0;
  double totalPrice = 0.0;
  Map<Product, int> productCounts = {};
  List<GlobalKey> itemKeys = [];
  bool _hasInternet = true;
  bool _checkingInternet = true;

  void scrollToCategory(int index) async {
    setState(() => selectedIndex = index);
    _isCategoryTapped = true;

    await Future.delayed(Duration(milliseconds: 100));

    final keyContext = itemKeys[index].currentContext;

    if (keyContext != null) {
      await Scrollable.ensureVisible(
        keyContext,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        // alignment: 0.1,
      );
    } else if (itemOffsets.containsKey(index)) {
      await _scrollController.animateTo(
        itemOffsets[index]!,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }

    await Future.delayed(const Duration(milliseconds: 200));
    _isCategoryTapped = false;
  }
  int? _isAppActive;

  @override
  void initState() {
    super.initState();
    _checkInternet();
    _getCategoryController.getItemCategory().then((_) {
      _getProductController.getProductList().then((_) {
        setState(() {
          itemKeys = List.generate(
            _getCategoryController.categoryList.length,
            (_) => GlobalKey(),
          );
        });
      });
    });
    _scrollController.addListener(_onScroll);
    _loadAppActiveStatus();
  }
  Future<void> _loadAppActiveStatus() async {
    final prefs = await SharedPreferencesService.getInstance();
    setState(() {
      _isAppActive = prefs.getInt(AppKeys.isAppActiveKey) ?? 0;
    });
  }
  void _checkInternet() async {
    _hasInternet = await NetworkUtils.hasInternet();
    setState(() {
      _checkingInternet = false;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Map<String, List<Product>> get allItems {
    final categories = _getCategoryController.categoryList;
    final products = _getProductController.productList;
    final Map<String, List<Product>> groupedItems = {};

    for (var category in categories) {
      groupedItems[category.name ?? ''] =
          products
              .where((product) => product.categoryId == category.id)
              .toList();
    }

    return groupedItems;
  }

  void _onScroll() {
    if (_isCategoryTapped) return; // Ignore scroll while category is tapped

    for (int i = 0; i < itemKeys.length; i++) {
      final keyContext = itemKeys[i].currentContext;
      if (keyContext != null) {
        final box = keyContext.findRenderObject() as RenderBox;
        final position = box.localToGlobal(Offset.zero);

        if (position.dy >= 0 && position.dy <= 150) {
          if (selectedIndex != i) {
            setState(() {
              selectedIndex = i;
            });
          }
          break;
        }
      }
    }
  }

  void _updateTotalPrice() {
    double newTotal = 0.0;
    for (var entry in productCounts.entries) {
      final price = double.tryParse(entry.key.price ?? '0') ?? 0;
      newTotal += entry.value * price;
    }
    setState(() => totalPrice = newTotal);
  }

  Future<void> _createOrderOnce({
    required BuildContext context,
    required String fromButton,
  }) async {

    final selectedProductData = productCounts.entries.map((entry) => {'id': entry.key.id, 'count': entry.value},).toList();
    await _createOrderController.createOrderCont(
      context: context,
      selectedItems: selectedProductData,
      customerName: '',
      customerMobile: '',
      cgst: '',
      sgst: '',
      serviceCharge: '',
      discount: '',
      fromButton: fromButton,
    );

  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        title: "Sale | Invoice",
        showBack: true,
        onBack: () => Navigator.pop(context),
        // showAdd: true,
      ),
      body:_checkingInternet
              ? const Center(child: CircularProgressIndicator())
              : !_hasInternet
              ? _noInternetWidget()
              : Obx(() {
                final categories = _getCategoryController.categoryList;
                if (_getCategoryController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (categories.isEmpty) {
                  return _emptyCategoryWidget();
                }

                return Column(
                  children: [
                    const SizedBox(height: 5),
                    Expanded(
                      child: Column(
                        children: [
                          SizedBox(height: 3,),
                          /// category
                          _buildCategoryPanel(categories),
                          SizedBox(height: 8,),
                          /// products
                          Expanded(
                            child: _buildGroupedProductSection(categories),
                          ),
                        ],
                      ),
                    ),
                    /// payment method
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0, left: 12),
                      child: Row(
                        children: [
                          _buildBorderButton('Cash'),
                          _buildBorderButton('Card'),
                          _buildBorderButton('UPI'),
                        ],
                      ),
                    ),

                    _buildFooterSection(context),
                  ],
                );
              }),
    );
  }
  void _showSubscriptionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Subscription Required",style: TextStyle(fontSize: 20),),
          content: const Text("Please subscribe to activate KOT printing.",style: TextStyle(fontSize: 14, color: AppColors.hintTextGrey),),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Later"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _launchURL("https://uxbill.com/");
              },
              child: const Text("Subscribe Now"),
            ),
          ],
        );
      },
    );
  }

  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildBorderButton(String value) {
    return Obx(() {
      final isSelected = _paymentMethodController.selectedPaymentMethod.value == value;

      return GestureDetector(
        onTap: () {
          _paymentMethodController.selectMethod(value);
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.accentGreen : Colors.white,
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.grey,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            value,
            style: TextStyle(
              color: isSelected ? AppColors.white : Colors.black,
              fontSize: 11,
            ),
          ),
        ),
      );
    });
  }

  Widget _noInternetWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.wifi_off, size: 60, color: Colors.red),
          SizedBox(height: 12),
          Text(
            'No Internet Connection',
            style: TextStyle(fontSize: 18, color: Colors.red),
          ),
        ],
      ),
    );
  }

  Widget _emptyCategoryWidget() {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonFont = screenWidth * 0.03;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'No categories found.\nPlease add your first category.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 16),
          CustomButton(
            textSize: buttonFont,
            text: "Add Category",
            radius: 100,
            width: screenWidth * 0.4,
            onTap: () {
            _selectedIndexController.changeTab(2);
            Future.delayed(const Duration(milliseconds: 300), () {
              Navigator.of(context).pop();
            });
          },
          )
          // ElevatedButton(
          //   onPressed: () {
          //     _selectedIndexController.changeTab(2);
          //     Future.delayed(const Duration(milliseconds: 300), () {
          //       Navigator.of(context).pop();
          //     });
          //   },
          //   child: const Text('Add Category'),
          // ),
        ],
      ),
    );
  }

  // Widget _buildCategoryPanel(List<CategoryModel> categories) {
  //   return SizedBox(
  //     height: 90,
  //     child: ListView.builder(
  //       scrollDirection: Axis.horizontal,
  //       itemCount: categories.length,
  //       padding: const EdgeInsets.symmetric(horizontal: 4),
  //       itemBuilder: (context, index) {
  //         final category = categories[index];
  //         final isSelected = selectedIndex == index;
  //         return GestureDetector(
  //           onTap: () {
  //             scrollToCategory(index);
  //           },
  //           child: Container(
  //             width: 80,
  //             margin: const EdgeInsets.only(right: 5),
  //             decoration: BoxDecoration(
  //               borderRadius: BorderRadius.circular(8),
  //               color:
  //               isSelected
  //                   ? AppColors.primary.withOpacity(0.1)
  //                   : Colors.transparent,
  //               border: Border.all(
  //                 color: isSelected ? AppColors.primary : Colors.grey.shade300,
  //                 width: 1.5,
  //               ),
  //             ),
  //             padding: const EdgeInsets.all(3),
  //             child: Column(
  //               mainAxisAlignment: MainAxisAlignment.center,
  //               children: [
  //                 CircleAvatar(
  //                   radius: 24,
  //                   backgroundColor: Colors.grey.shade200,
  //                   backgroundImage: category.image != null && category.image!.isNotEmpty
  //                       ? NetworkImage(
  //                     '${ApiConstants.ImageBaseUrl}/${category.image}',
  //                   )
  //                       : const AssetImage(
  //                     "assets/images/placeholder.png",
  //                   ) as ImageProvider,
  //                 ),
  //                 const SizedBox(height: 6),
  //                 SizedBox(
  //                   width: 68,
  //                   child: FittedBox(
  //                     fit: BoxFit.scaleDown,
  //                     child: Text(
  //                       "${category.name ?? ''} (${category.productCount ?? 0})",
  //                       textAlign: TextAlign.center,
  //                       maxLines: 2,
  //                       style: TextStyle(
  //                         fontSize: 12,
  //                         fontWeight: FontWeight.w500,
  //                         color: isSelected ? AppColors.primary : Colors.black,
  //                       ),
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         );
  //       },
  //     ),
  //   );
  // }
  Widget _buildCategoryPanel(List<CategoryModel> categories) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Dynamic sizes
    final itemWidth = screenWidth * 0.20; // ~22% of screen width
    final itemHeight = itemWidth * 1.2;   // height relative to width
    final avatarRadius = itemHeight * 0.25; // avatar scales with height
    final textBoxWidth = itemWidth * 0.85;

    return SizedBox(
      height: itemHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedIndex == index;

          return GestureDetector(
            onTap: () {
              scrollToCategory(index);
            },
            child: Container(
              width: itemWidth,
              height: itemHeight,
              margin: const EdgeInsets.only(right: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: isSelected
                    ? AppColors.primary.withOpacity(0.1)
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.grey.shade300,
                  width: 1.5,
                ),
              ),
              padding: const EdgeInsets.all(4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: avatarRadius,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: category.image != null && category.image!.isNotEmpty
                        ? NetworkImage(
                      '${ApiConstants.ImageBaseUrl}/${category.image}',
                    )
                        : const AssetImage(
                      "assets/images/placeholder.png",
                    ) as ImageProvider,
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: textBoxWidth,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        "${category.name ?? ''} (${category.productCount ?? 0})",
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: itemHeight * 0.10, // ✅ font scales with height
                          fontWeight: FontWeight.w500,
                          color: isSelected ? AppColors.primary : Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }


  Widget _buildGroupedProductSection(List<CategoryModel> categories) {
    if (categories.isEmpty || itemKeys.length != categories.length) {
      return const Center(child: CircularProgressIndicator());
    }

    final grouped = allItems;

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final products = grouped[category.name] ?? [];

        return LayoutBuilder(
          builder: (context, constraints) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final box =
                  itemKeys[index].currentContext?.findRenderObject()
                      as RenderBox?;
              if (box != null && box.hasSize) {
                final offset = box.localToGlobal(
                  Offset.zero,
                  ancestor: context.findRenderObject(),
                );
                itemOffsets[index] = _scrollController.offset + offset.dy;
              }
            });

            return Container(
              key: itemKeys[index],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name ?? '',
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 1,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    itemCount: products.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.5,
                        ),
                    itemBuilder: (context, prodIndex) {
                      final product = products[prodIndex];
                      final currentCount = productCounts[product] ?? 0;

                      return ProductCard(
                        product: product,
                        count: currentCount, // ✅ synced with parent
                        onCountChanged: (newCount) {
                          if (newCount == 0) {
                            productCounts.remove(product);
                          } else {
                            productCounts[product] = newCount;
                          }

                          _updateTotalPrice();
                          setState(() {}); // rebuild UI
                        },
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFooterSection(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        6,
        12,
        6 + MediaQuery.of(context).padding.bottom,
      ),
      color: AppColors.white,
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: CustomButton(
              text: "KOT",
              onTap: totalPrice < 1
                      ? null
                      : () async {
                        if (productCounts.isEmpty) return;
                        if (_isAppActive == 0) {
                          _showSubscriptionDialog(context);
                          return;
                        }
                        await _createOrderOnce(context: context, fromButton: "kot");
                        final now = DateTime.now();
                        final kotDate = "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}";
                        final kotTime = TimeOfDay.fromDateTime(
                          now,
                        ).format(context);
                        await PrinterService.printKot(context, productCounts, kotDate, kotTime,);
                      },
              height: 40,
              textSize: 12,
              radius: 5,
              isDisabled: totalPrice < 1,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 1,
            child: CustomButton(
              text: "Bill",
              onTap: () async {
                await _createOrderOnce(context: context, fromButton: "BillButton");
              },
              height: 40,
              textSize: 12,
              radius: 5,
              isDisabled: totalPrice < 1 ,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 1,
            child: GestureDetector(
              onTap: totalPrice < 1 ? null
                      : () {
                        final selectedProductData =
                            productCounts.entries
                                .map(
                                  (entry) => {
                                    'id': entry.key.id,
                                    'count': entry.value,
                                  },
                                )
                                .toList();
                        Get.toNamed(
                          AppRoutes.customerDetail,
                          arguments: selectedProductData,
                        );
                      },
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color:totalPrice < 1
                          ? AppColors.lighterGrey
                          : AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '₹ ${totalPrice.toStringAsFixed(1)}',
                      style: TextStyle(
                        color: totalPrice < 1 ? AppColors.darkGrey : Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Detail Invoice',
                      style: TextStyle(
                        color: totalPrice < 1
                                ? AppColors.darkGrey
                                : AppColors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}