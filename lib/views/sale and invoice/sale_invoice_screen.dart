import 'dart:async';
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
  final GetCategoryController _getCategoryController = Get.put(GetCategoryController());
  final GetProductController _getProductController = Get.put(GetProductController());
  final SelectedIndexController _selectedIndexController = Get.put(SelectedIndexController());
  final CreateOrderController _createOrderController = Get.put(CreateOrderController());
  final PaymentMethodController _paymentMethodController = Get.put(PaymentMethodController());

  final ScrollController _scrollController = ScrollController();
  final ScrollController _categoryScrollController = ScrollController();

  // keys for category header containers (vertical list)
  List<GlobalKey> itemKeys = [];
  // keys for category tiles (horizontal list)
  List<GlobalKey> categoryKeys = [];

  bool _isCategoryTapped = false;
  bool _isScrollingToCategory = false;

  int selectedIndex = 0;
  double totalPrice = 0.0;
  Map<Product, int> productCounts = {};
  bool _hasInternet = true;
  bool _checkingInternet = true;
  int? _isAppActive;

  // debounce timer for onScroll
  Timer? _scrollDebounce;

  @override
  void initState() {
    super.initState();
    _checkInternet();

    // Load categories + products, then create keys.
    _getCategoryController.getItemCategory().then((_) async {
      await _getProductController.getProductList();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final len = _getCategoryController.categoryList.length;
        setState(() {
          itemKeys = List.generate(len, (_) => GlobalKey());
          categoryKeys = List.generate(len, (_) => GlobalKey());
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
    _scrollDebounce?.cancel();
    _scrollController.dispose();
    _categoryScrollController.dispose();
    super.dispose();
  }

  Map<String, List<Product>> get allItems {
    final categories = _getCategoryController.categoryList;
    final products = _getProductController.productList;
    final Map<String, List<Product>> groupedItems = {};

    for (var category in categories) {
      groupedItems[category.name ?? ''] =
          products.where((product) => product.categoryId == category.id).toList();
    }

    return groupedItems;
  }

  // ---------- SMOOTH PARALLEL SCROLL (category tile + vertical section) ----------
  Future<void> scrollToCategory(int index) async {
    if (_isScrollingToCategory) return;

    setState(() {
      selectedIndex = index;
      _isCategoryTapped = true;
      _isScrollingToCategory = true;
    });

    final List<Future> futures = [];

    // 1) Try to ensure the horizontal category tile is visible using its key (preferred)
    if (index < categoryKeys.length) {
      final catKeyCtx = categoryKeys[index].currentContext;
      if (catKeyCtx != null) {
        futures.add(
          // This will scroll the horizontal list to make tile visible
          Scrollable.ensureVisible(
            catKeyCtx,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeInOut,
            alignment: 0.5, // center the category tile horizontally
          ),
        );
      } else {
        // fallback to older numeric calculation if context not available
        futures.add(_scrollCategoryToVisible(index));
      }
    } else {
      futures.add(_scrollCategoryToVisible(index));
    }

    // 2) Ensure the vertical category header is visible in the main CustomScrollView
    if (index < itemKeys.length) {
      final headerCtx = itemKeys[index].currentContext;
      if (headerCtx != null) {
        futures.add(
          Scrollable.ensureVisible(
            headerCtx,
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeInOut,
            alignment: 0.0, // align top of the header to top of viewport
          ),
        );
      }
    }

    // Run both animations concurrently for smooth feel
    try {
      await Future.wait(futures);
    } catch (_) {
      // ignore any ensureVisible failures and continue
    }

    // Reset flags immediately after the animations finish
    if (mounted) {
      setState(() {
        _isCategoryTapped = false;
        _isScrollingToCategory = false;
      });
    }
  }

  // Older fallback numeric scroll for horizontal list — safe & guarded
  Future<void> _scrollCategoryToVisible(int index) async {
    final categories = _getCategoryController.categoryList;
    if (categories.isEmpty || index >= categories.length) return;

    if (!_categoryScrollController.hasClients) return;

    final screenWidth = MediaQuery.of(context).size.width;
    final itemWidth = screenWidth * 0.20 + 5; // item width + margin
    final targetOffset = (index * itemWidth) - (screenWidth * 0.4);

    final clamped = targetOffset.clamp(0.0, _categoryScrollController.position.maxScrollExtent);
    await _categoryScrollController.animateTo(
      clamped,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
    );
  }

  // ---------- DEBOUNCED ON-SCROLL (improved efficiency) ----------
  void _onScroll() {
    // If user tapped a category and we are scrolling to it, ignore automatic selection
    if (_isCategoryTapped || _isScrollingToCategory) return;

    // debounce so we don't run expensive loop every frame
    _scrollDebounce?.cancel();
    _scrollDebounce = Timer(const Duration(milliseconds: 70), () {
      if (!mounted) return;

      int newSelectedIndex = selectedIndex;
      final viewportLimit = MediaQuery.of(context).size.height * 0.28;

      for (int i = 0; i < itemKeys.length; i++) {
        final keyContext = itemKeys[i].currentContext;
        if (keyContext == null) continue;

        final box = keyContext.findRenderObject() as RenderBox?;
        if (box == null || !box.hasSize) continue;

        final position = box.localToGlobal(Offset.zero);

        // if header is near top area of viewport -> select it
        if (position.dy >= -60 && position.dy <= viewportLimit) {
          newSelectedIndex = i;
          break;
        } else if (position.dy > viewportLimit) {
          newSelectedIndex = (i - 1).clamp(0, itemKeys.length - 1);
          break;
        }
      }

      if (newSelectedIndex != selectedIndex) {
        setState(() {
          selectedIndex = newSelectedIndex;
        });
        // make the horizontal category visible (no await - fire and forget for snappy UI)
        _scrollCategoryToVisible(newSelectedIndex);
      }
    });
  }

  void _updateTotalPrice() {
    double newTotal = 0.0;
    for (var entry in productCounts.entries) {
      final price = double.tryParse(entry.key.price ?? '0') ?? 0;
      newTotal += entry.value * price;
    }
    if (totalPrice != newTotal) {
      setState(() => totalPrice = newTotal);
    }
  }

  Future<void> _createOrderOnce({
    required BuildContext context,
    required String fromButton,
  }) async {
    final selectedProductData = productCounts.entries
        .map((entry) => {'id': entry.key.id, 'count': entry.value})
        .toList();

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
      ),
      body: _checkingInternet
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

        // Ensure keys are created if categories changed after init
        if (itemKeys.length != categories.length || categoryKeys.length != categories.length) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            setState(() {
              final len = categories.length;
              itemKeys = List.generate(len, (_) => GlobalKey());
              categoryKeys = List.generate(len, (_) => GlobalKey());
            });
          });
        }

        return Column(
          children: [
            const SizedBox(height: 5),
            Expanded(
              child: Column(
                children: [
                  const SizedBox(height: 3),
                  /// category
                  _buildCategoryPanel(categories),
                  const SizedBox(height: 8),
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

  // ---------- UI helpers (same as before, just category tile gets a key) ----------
  Widget _buildCategoryPanel(List<CategoryModel> categories) {
    final screenWidth = MediaQuery.of(context).size.width;
    final itemWidth = screenWidth * 0.20;
    final itemHeight = itemWidth * 1.1;
    final avatarRadius = itemHeight * 0.30;
    final textBoxWidth = itemWidth * 0.85;

    return SizedBox(
      height: itemHeight,
      child: ListView.builder(
        controller: _categoryScrollController,
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedIndex == index;

          return GestureDetector(
            onTap: () => scrollToCategory(index),
            child: Container(
              key: categoryKeys.length > index ? categoryKeys[index] : null, // key for ensureVisible
              width: itemWidth,
              height: itemHeight,
              margin: const EdgeInsets.only(right: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.grey.shade300,
                  width: 0.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: avatarRadius,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: category.image != null && category.image!.isNotEmpty
                        ? NetworkImage('${ApiConstants.ImageBaseUrl}/${category.image}')
                        : const AssetImage("assets/images/placeholder.png") as ImageProvider,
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
                          fontSize: itemHeight * 0.10,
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

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        for (int index = 0; index < categories.length; index++) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 8,right: 8, bottom: 6),
              /// Category name container
              child: Container(
                // color: Colors.red,
                key: itemKeys.length > index ? itemKeys[index] : null, // key for RenderBox (vertical headers)
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      categories[index].name ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      height: 1,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                    (context, prodIndex) {
                  final products = grouped[categories[index].name] ?? [];
                  final product = products[prodIndex];
                  final currentCount = productCounts[product] ?? 0;

                  return ProductCard(
                    product: product,
                    count: currentCount,
                    onCountChanged: (newCount) {
                      if (newCount == 0) {
                        if (productCounts.containsKey(product)) {
                          productCounts.remove(product);
                          _updateTotalPrice();
                        }
                      } else {
                        if (productCounts[product] != newCount) {
                          productCounts[product] = newCount;
                          _updateTotalPrice();
                        }
                      }
                    },
                  );
                },
                childCount: grouped[categories[index].name]?.length ?? 0,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 10,
                childAspectRatio: 0.5,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
        ]
      ],
    );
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
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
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
        ],
      ),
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
                final kotTime = TimeOfDay.fromDateTime(now).format(context);
                await PrinterService.printKot(context, productCounts, kotDate, kotTime);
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
              isDisabled: totalPrice < 1,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 1,
            child: GestureDetector(
              onTap: totalPrice < 1
                  ? null
                  : () {
                final selectedProductData = productCounts.entries
                    .map((entry) => {
                  'id': entry.key.id,
                  'count': entry.value,
                })
                    .toList();
                Get.toNamed(
                  AppRoutes.customerDetail,
                  arguments: selectedProductData,
                );
              },
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: totalPrice < 1 ? AppColors.lighterGrey : AppColors.primary,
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
                        color: totalPrice < 1 ? AppColors.darkGrey : AppColors.white,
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

  void _showSubscriptionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Subscription Required", style: TextStyle(fontSize: 20)),
          content: const Text("Please subscribe to activate KOT printing.",
              style: TextStyle(fontSize: 14, color: AppColors.hintTextGrey)),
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
}



// class SaleInvoiceScreen extends StatefulWidget {
//   const SaleInvoiceScreen({super.key});
//
//   @override
//   State<SaleInvoiceScreen> createState() => _SaleInvoiceScreenState();
// }
//
// class _SaleInvoiceScreenState extends State<SaleInvoiceScreen> {
//   final GetCategoryController _getCategoryController = Get.put(GetCategoryController());
//   final GetProductController _getProductController = Get.put(GetProductController());
//   final SelectedIndexController _selectedIndexController = Get.put(SelectedIndexController());
//   final CreateOrderController _createOrderController = Get.put(CreateOrderController());
//   final PaymentMethodController _paymentMethodController = Get.put(PaymentMethodController());
//
//   final ScrollController _scrollController = ScrollController();
//   final ScrollController _categoryScrollController = ScrollController();
//
//   bool _isCategoryTapped = false;
//   bool _isScrollingToCategory = false;
//
//   int selectedIndex = 0;
//   double totalPrice = 0.0;
//   Map<Product, int> productCounts = {};
//   List<GlobalKey> itemKeys = [];
//   bool _hasInternet = true;
//   bool _checkingInternet = true;
//   int? _isAppActive;
//
//   // void scrollToCategory(int index) async {
//   //   if (_isScrollingToCategory) return;
//   //
//   //   setState(() {
//   //     selectedIndex = index;
//   //     _isCategoryTapped = true;
//   //     _isScrollingToCategory = true;
//   //   });
//   //
//   //   // Scroll category horizontally to show selected category
//   //   await _scrollCategoryToVisible(index);
//   //
//   //   // Small delay to ensure category scroll completes
//   //   await Future.delayed(const Duration(milliseconds: 100));
//   //
//   //   // Scroll products vertically to show category section
//   //   final keyContext = itemKeys[index].currentContext;
//   //   if (keyContext != null) {
//   //     await Scrollable.ensureVisible(
//   //       keyContext,
//   //       duration: const Duration(milliseconds: 400),
//   //       curve: Curves.easeInOut,
//   //       alignment: 0.0,
//   //     );
//   //   }
//   //
//   //   // Reset flags after animation
//   //   await Future.delayed(const Duration(milliseconds: 500));
//   //   setState(() {
//   //     _isCategoryTapped = false;
//   //     _isScrollingToCategory = false;
//   //   });
//   // }
//   void scrollToCategory(int index) async {
//     if (_isScrollingToCategory) return;
//
//     setState(() {
//       selectedIndex = index;
//       _isCategoryTapped = true;
//       _isScrollingToCategory = true;
//     });
//
//     final keyContext = itemKeys[index].currentContext;
//
//     // Run horizontal + vertical scroll together
//     await Future.wait([
//       _scrollCategoryToVisible(index),
//       if (keyContext != null)
//         Scrollable.ensureVisible(
//           keyContext,
//           duration: const Duration(milliseconds: 400),
//           curve: Curves.easeInOut,
//           alignment: 0.0,
//         ),
//     ]);
//
//     // Reset flags immediately after animation completes
//     setState(() {
//       _isCategoryTapped = false;
//       _isScrollingToCategory = false;
//     });
//   }
//
//   Future<void> _scrollCategoryToVisible(int index) async {
//     final categories = _getCategoryController.categoryList;
//     if (categories.isEmpty || index >= categories.length) return;
//
//     final screenWidth = MediaQuery.of(context).size.width;
//     final itemWidth = screenWidth * 0.20 + 5; // item width + margin
//     final scrollOffset = (index * itemWidth) - (screenWidth * 0.4); // Center the item
//
//     await _categoryScrollController.animateTo(
//       scrollOffset.clamp(0.0, _categoryScrollController.position.maxScrollExtent),
//       duration: const Duration(milliseconds: 300),
//       curve: Curves.easeInOut,
//     );
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     _checkInternet();
//     _getCategoryController.getItemCategory().then((_) {
//       _getProductController.getProductList().then((_) {
//         setState(() {
//           itemKeys = List.generate(
//             _getCategoryController.categoryList.length,
//                 (_) => GlobalKey(),
//           );
//         });
//       });
//     });
//     _scrollController.addListener(_onScroll);
//     _loadAppActiveStatus();
//   }
//
//   Future<void> _loadAppActiveStatus() async {
//     final prefs = await SharedPreferencesService.getInstance();
//     setState(() {
//       _isAppActive = prefs.getInt(AppKeys.isAppActiveKey) ?? 0;
//     });
//   }
//
//   void _checkInternet() async {
//     _hasInternet = await NetworkUtils.hasInternet();
//     setState(() {
//       _checkingInternet = false;
//     });
//   }
//
//   @override
//   void dispose() {
//     _scrollController.dispose();
//     _categoryScrollController.dispose();
//     super.dispose();
//   }
//
//   Map<String, List<Product>> get allItems {
//     final categories = _getCategoryController.categoryList;
//     final products = _getProductController.productList;
//     final Map<String, List<Product>> groupedItems = {};
//
//     for (var category in categories) {
//       groupedItems[category.name ?? ''] =
//           products.where((product) => product.categoryId == category.id).toList();
//     }
//
//     return groupedItems;
//   }
//
//   void _onScroll() {
//     if (_isCategoryTapped || _isScrollingToCategory) return;
//
//     int newSelectedIndex = selectedIndex;
//
//     // Find which category section is currently visible
//     for (int i = 0; i < itemKeys.length; i++) {
//       final keyContext = itemKeys[i].currentContext;
//       if (keyContext != null) {
//         final box = keyContext.findRenderObject() as RenderBox?;
//         if (box != null && box.hasSize) {
//           final position = box.localToGlobal(Offset.zero);
//
//           // Check if this category section is in the viewport
//           if (position.dy >= -50 && position.dy <= 200) {
//             newSelectedIndex = i;
//             break;
//           } else if (position.dy > 200) {
//             // If current section is below viewport, previous section should be selected
//             newSelectedIndex = (i - 1).clamp(0, itemKeys.length - 1);
//             break;
//           }
//         }
//       }
//     }
//
//     // Update selected index and scroll category if needed
//     if (newSelectedIndex != selectedIndex) {
//       setState(() {
//         selectedIndex = newSelectedIndex;
//       });
//       _scrollCategoryToVisible(newSelectedIndex);
//     }
//   }
//
//   void _updateTotalPrice() {
//     double newTotal = 0.0;
//     for (var entry in productCounts.entries) {
//       final price = double.tryParse(entry.key.price ?? '0') ?? 0;
//       newTotal += entry.value * price;
//     }
//     // ✅ Only setState if total actually changed
//     if (totalPrice != newTotal) {
//       setState(() => totalPrice = newTotal);
//     }
//   }
//
//   Future<void> _createOrderOnce({
//     required BuildContext context,
//     required String fromButton,
//   }) async {
//     final selectedProductData = productCounts.entries.map((entry) => {
//       'id': entry.key.id,
//       'count': entry.value
//     }).toList();
//
//     await _createOrderController.createOrderCont(
//       context: context,
//       selectedItems: selectedProductData,
//       customerName: '',
//       customerMobile: '',
//       cgst: '',
//       sgst: '',
//       serviceCharge: '',
//       discount: '',
//       fromButton: fromButton,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.white,
//       appBar: CustomAppBar(
//         title: "Sale | Invoice",
//         showBack: true,
//         onBack: () => Navigator.pop(context),
//       ),
//       body: _checkingInternet
//           ? const Center(child: CircularProgressIndicator())
//           : !_hasInternet
//           ? _noInternetWidget()
//           : Obx(() {
//         final categories = _getCategoryController.categoryList;
//         if (_getCategoryController.isLoading.value) {
//           return const Center(child: CircularProgressIndicator());
//         }
//
//         if (categories.isEmpty) {
//           return _emptyCategoryWidget();
//         }
//
//         return Column(
//           children: [
//             const SizedBox(height: 5),
//             Expanded(
//               child: Column(
//                 children: [
//                   const SizedBox(height: 3),
//                   /// category
//                   _buildCategoryPanel(categories),
//                   const SizedBox(height: 8),
//                   /// products
//                   Expanded(
//                     child: _buildGroupedProductSection(categories),
//                   ),
//                 ],
//               ),
//             ),
//             /// payment method
//             Padding(
//               padding: const EdgeInsets.only(top: 8.0, left: 12),
//               child: Row(
//                 children: [
//                   _buildBorderButton('Cash'),
//                   _buildBorderButton('Card'),
//                   _buildBorderButton('UPI'),
//                 ],
//               ),
//             ),
//             _buildFooterSection(context),
//           ],
//         );
//       }),
//     );
//   }
//
//   void _showSubscriptionDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (_) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           title: const Text("Subscription Required", style: TextStyle(fontSize: 20)),
//           content: const Text("Please subscribe to activate KOT printing.",
//               style: TextStyle(fontSize: 14, color: AppColors.hintTextGrey)),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text("Later"),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.pop(context);
//                 _launchURL("https://uxbill.com/");
//               },
//               child: const Text("Subscribe Now"),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   void _launchURL(String url) async {
//     final uri = Uri.parse(url);
//     if (await canLaunchUrl(uri)) {
//       await launchUrl(uri, mode: LaunchMode.externalApplication);
//     }
//   }
//
//   Widget _buildBorderButton(String value) {
//     return Obx(() {
//       final isSelected = _paymentMethodController.selectedPaymentMethod.value == value;
//
//       return GestureDetector(
//         onTap: () {
//           _paymentMethodController.selectMethod(value);
//         },
//         child: Container(
//           margin: const EdgeInsets.symmetric(horizontal: 6),
//           padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
//           decoration: BoxDecoration(
//             color: isSelected ? AppColors.accentGreen : Colors.white,
//             border: Border.all(
//               color: isSelected ? AppColors.primary : Colors.grey,
//               width: 1,
//             ),
//             borderRadius: BorderRadius.circular(4),
//           ),
//           child: Text(
//             value,
//             style: TextStyle(
//               color: isSelected ? AppColors.white : Colors.black,
//               fontSize: 11,
//             ),
//           ),
//         ),
//       );
//     });
//   }
//
//   Widget _noInternetWidget() {
//     return const Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.wifi_off, size: 60, color: Colors.red),
//           SizedBox(height: 12),
//           Text(
//             'No Internet Connection',
//             style: TextStyle(fontSize: 18, color: Colors.red),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _emptyCategoryWidget() {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final buttonFont = screenWidth * 0.03;
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const Text(
//             'No categories found.\nPlease add your first category.',
//             textAlign: TextAlign.center,
//             style: TextStyle(fontSize: 12),
//           ),
//           const SizedBox(height: 16),
//           CustomButton(
//             textSize: buttonFont,
//             text: "Add Category",
//             radius: 100,
//             width: screenWidth * 0.4,
//             onTap: () {
//               _selectedIndexController.changeTab(2);
//               Future.delayed(const Duration(milliseconds: 300), () {
//                 Navigator.of(context).pop();
//               });
//             },
//           )
//         ],
//       ),
//     );
//   }
//
//   Widget _buildCategoryPanel(List<CategoryModel> categories) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final itemWidth = screenWidth * 0.20;
//     final itemHeight = itemWidth * 1.2;
//     final avatarRadius = itemHeight * 0.25;
//     final textBoxWidth = itemWidth * 0.85;
//
//     return SizedBox(
//       height: itemHeight,
//       child: ListView.builder(
//         controller: _categoryScrollController,
//         scrollDirection: Axis.horizontal,
//         itemCount: categories.length,
//         padding: const EdgeInsets.symmetric(horizontal: 4),
//         itemBuilder: (context, index) {
//           final category = categories[index];
//           final isSelected = selectedIndex == index;
//
//           return GestureDetector(
//             onTap: () {
//               scrollToCategory(index);
//             },
//             child: Container(
//               width: itemWidth,
//               height: itemHeight,
//               margin: const EdgeInsets.only(right: 5),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(8),
//                 color: isSelected
//                     ? AppColors.primary.withOpacity(0.1)
//                     : Colors.transparent,
//                 border: Border.all(
//                   color: isSelected ? AppColors.primary : Colors.grey.shade300,
//                   width: 1.5,
//                 ),
//               ),
//               padding: const EdgeInsets.all(4),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircleAvatar(
//                     radius: avatarRadius,
//                     backgroundColor: Colors.grey.shade200,
//                     backgroundImage: category.image != null && category.image!.isNotEmpty
//                         ? NetworkImage('${ApiConstants.ImageBaseUrl}/${category.image}')
//                         : const AssetImage("assets/images/placeholder.png") as ImageProvider,
//                   ),
//                   const SizedBox(height: 6),
//                   SizedBox(
//                     width: textBoxWidth,
//                     child: FittedBox(
//                       fit: BoxFit.scaleDown,
//                       child: Text(
//                         "${category.name ?? ''} (${category.productCount ?? 0})",
//                         textAlign: TextAlign.center,
//                         maxLines: 2,
//                         style: TextStyle(
//                           fontSize: itemHeight * 0.10,
//                           fontWeight: FontWeight.w500,
//                           color: isSelected ? AppColors.primary : Colors.black,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   // Widget _buildGroupedProductSection(List<CategoryModel> categories) {
//   //   if (categories.isEmpty || itemKeys.length != categories.length) {
//   //     return const Center(child: CircularProgressIndicator());
//   //   }
//   //
//   //   final grouped = allItems;
//   //
//   //   return ListView.builder(
//   //     controller: _scrollController,
//   //     padding: const EdgeInsets.symmetric(horizontal: 8),
//   //     itemCount: categories.length,
//   //     itemBuilder: (context, index) {
//   //       final category = categories[index];
//   //       final products = grouped[category.name] ?? [];
//   //
//   //       return Container(
//   //         // color: Colors.red,
//   //         key: itemKeys[index],
//   //         margin: const EdgeInsets.only(bottom: 8),
//   //         child: Column(
//   //           crossAxisAlignment: CrossAxisAlignment.start,
//   //           children: [
//   //             Text(
//   //               category.name ?? '',
//   //               style: const TextStyle(
//   //                 fontSize: 16,
//   //                 color: AppColors.primary,
//   //                 fontWeight: FontWeight.bold,
//   //               ),
//   //             ),
//   //             Container(
//   //               width: double.infinity,
//   //               height: 1,
//   //               color: AppColors.primary,
//   //             ),
//   //             const SizedBox(height: 8),
//   //             GridView.builder(
//   //               itemCount: products.length,
//   //               shrinkWrap: true,
//   //               physics: const NeverScrollableScrollPhysics(),
//   //               padding: EdgeInsets.zero,
//   //               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//   //                 crossAxisCount: 4,
//   //                 crossAxisSpacing: 8,
//   //                 mainAxisSpacing: 10,
//   //                 childAspectRatio: 0.5,
//   //               ),
//   //               itemBuilder: (context, prodIndex) {
//   //                 final product = products[prodIndex];
//   //                 final currentCount = productCounts[product] ?? 0;
//   //
//   //                 return ProductCard(
//   //                   product: product,
//   //                   count: currentCount,
//   //                   onCountChanged: (newCount) {
//   //                     // ✅ Optimized state update - only change what's necessary
//   //                     if (newCount == 0) {
//   //                       if (productCounts.containsKey(product)) {
//   //                         productCounts.remove(product);
//   //                         _updateTotalPrice();
//   //                       }
//   //                     } else {
//   //                       if (productCounts[product] != newCount) {
//   //                         productCounts[product] = newCount;
//   //                         _updateTotalPrice();
//   //                       }
//   //                     }
//   //                   },
//   //                 );
//   //               },
//   //             ),
//   //           ],
//   //         ),
//   //       );
//   //     },
//   //   );
//   // }
//   Widget _buildGroupedProductSection(List<CategoryModel> categories) {
//     if (categories.isEmpty || itemKeys.length != categories.length) {
//       return const Center(child: CircularProgressIndicator());
//     }
//
//     final grouped = allItems;
//
//     return CustomScrollView(
//       controller: _scrollController,
//       slivers: [
//         for (int index = 0; index < categories.length; index++) ...[
//           // ⬇️ KEY yahan (Container) par rakho, SliverToBoxAdapter par nahi
//           SliverToBoxAdapter(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//               child: Container(
//                 key: itemKeys[index], // <-- important: RenderBox milega
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       categories[index].name ?? '',
//                       style: const TextStyle(
//                         fontSize: 16,
//                         color: AppColors.primary,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     Container(
//                       width: double.infinity,
//                       height: 1,
//                       color: AppColors.primary,
//                       margin: const EdgeInsets.only(top: 4),
//                     ),
//                     const SizedBox(height: 8),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//
//           // Products grid (lazy)
//           SliverPadding(
//             padding: const EdgeInsets.symmetric(horizontal: 8),
//             sliver: SliverGrid(
//               delegate: SliverChildBuilderDelegate(
//                     (context, prodIndex) {
//                   final products = grouped[categories[index].name] ?? [];
//                   final product = products[prodIndex];
//                   final currentCount = productCounts[product] ?? 0;
//
//                   return ProductCard(
//                     product: product,
//                     count: currentCount,
//                     onCountChanged: (newCount) {
//                       if (newCount == 0) {
//                         if (productCounts.containsKey(product)) {
//                           productCounts.remove(product);
//                           _updateTotalPrice();
//                         }
//                       } else {
//                         if (productCounts[product] != newCount) {
//                           productCounts[product] = newCount;
//                           _updateTotalPrice();
//                         }
//                       }
//                     },
//                   );
//                 },
//                 childCount: grouped[categories[index].name]?.length ?? 0,
//               ),
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 4,
//                 crossAxisSpacing: 8,
//                 mainAxisSpacing: 10,
//                 childAspectRatio: 0.5,
//               ),
//             ),
//           ),
//
//           const SliverToBoxAdapter(child: SizedBox(height: 8)),
//         ],
//       ],
//     );
//   }
//
//
//
//   Widget _buildFooterSection(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.fromLTRB(
//         12,
//         6,
//         12,
//         6 + MediaQuery.of(context).padding.bottom,
//       ),
//       color: AppColors.white,
//       child: Row(
//         children: [
//           Expanded(
//             flex: 1,
//             child: CustomButton(
//               text: "KOT",
//               onTap: totalPrice < 1
//                   ? null
//                   : () async {
//                 if (productCounts.isEmpty) return;
//                 if (_isAppActive == 0) {
//                   _showSubscriptionDialog(context);
//                   return;
//                 }
//                 await _createOrderOnce(context: context, fromButton: "kot");
//                 final now = DateTime.now();
//                 final kotDate = "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}";
//                 final kotTime = TimeOfDay.fromDateTime(now).format(context);
//                 await PrinterService.printKot(context, productCounts, kotDate, kotTime);
//               },
//               height: 40,
//               textSize: 12,
//               radius: 5,
//               isDisabled: totalPrice < 1,
//             ),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             flex: 1,
//             child: CustomButton(
//               text: "Bill",
//               onTap: () async {
//                 await _createOrderOnce(context: context, fromButton: "BillButton");
//               },
//               height: 40,
//               textSize: 12,
//               radius: 5,
//               isDisabled: totalPrice < 1,
//             ),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             flex: 1,
//             child: GestureDetector(
//               onTap: totalPrice < 1
//                   ? null
//                   : () {
//                 final selectedProductData = productCounts.entries
//                     .map((entry) => {
//                   'id': entry.key.id,
//                   'count': entry.value,
//                 })
//                     .toList();
//                 Get.toNamed(
//                   AppRoutes.customerDetail,
//                   arguments: selectedProductData,
//                 );
//               },
//               child: Container(
//                 height: 40,
//                 decoration: BoxDecoration(
//                   color: totalPrice < 1 ? AppColors.lighterGrey : AppColors.primary,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 alignment: Alignment.center,
//                 padding: const EdgeInsets.symmetric(horizontal: 12),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       '₹ ${totalPrice.toStringAsFixed(1)}',
//                       style: TextStyle(
//                         color: totalPrice < 1 ? AppColors.darkGrey : Colors.white,
//                         fontWeight: FontWeight.w600,
//                         fontSize: 14,
//                       ),
//                     ),
//                     Text(
//                       'Detail Invoice',
//                       style: TextStyle(
//                         color: totalPrice < 1 ? AppColors.darkGrey : AppColors.white,
//                         fontSize: 11,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

