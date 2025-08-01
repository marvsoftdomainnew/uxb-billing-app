import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:billing_app/roots/routes.dart';
import 'package:billing_app/views/dashboard/home/home_screen.dart';
import 'package:billing_app/views/dashboard/social_media_screen.dart';
import 'package:billing_app/views/order/order_screen.dart';
import 'package:billing_app/views/product/product_screen.dart';
import 'package:billing_app/views/dashboard/setting_screen.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_keys.dart';
import '../../models/responses/update_profile_response.dart';
import '../../services/sharedpreferences_service.dart';
import '../../viewmodels/selected_index_controller.dart';
import '../../viewmodels/logout_controller.dart';
import '../../widgets/custom_appBar.dart';
import '../../widgets/custom_floating_button.dart';

class DashboardScreen extends StatefulWidget {
  DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final LogoutController _logoutController = Get.put(LogoutController());
  final SelectedIndexController _selectedIndexController = Get.put(SelectedIndexController(),);
  PersistentBottomSheetController? _noInternetSheetController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<String> _titles = [
    "Home",
    "Orders",
    "Product",
    "Follow Us",
    "Settings",
  ];

  final List<Widget> _pages = [
    HomeScreen(),
    OrderScreen(),
    ProductScreen(),
    SocialMediaScreen(),
    SettingScreen(),
  ];

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isConnected = true;

  @override
  void initState() {
    super.initState();
    _monitorConnectivity();
    _requestPermissionsAndPrompt();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  final Rxn<DateTime> _lastBackPressed = Rxn<DateTime>();

  Future<bool> _onWillPop() async {
    if (_scaffoldKey.currentState?.isDrawerOpen == true) {
      Navigator.of(context).pop();
      return false;
    }

    if (_selectedIndexController.selectedIndex.value != 0) {
      _selectedIndexController.changeTab(0);
      return false;
    }

    DateTime now = DateTime.now();
    if (_lastBackPressed.value == null ||
        now.difference(_lastBackPressed.value!) > const Duration(seconds: 3)) {
      _lastBackPressed.value = now;
      Fluttertoast.showToast(msg: "Press back again to exit");
      return false;
    }
    return true;
  }

  // @override
  // Widget build(BuildContext context) {
  //   return WillPopScope(
  //     onWillPop: _onWillPop,
  //     child: Obx(() {
  //       final index = _selectedIndexController.selectedIndex.value;
  //       return Scaffold(
  //         key: _scaffoldKey,
  //         drawer: index == 0 ? _buildDrawer() : null,
  //         appBar: CustomAppBar(
  //           title: _titles[index],
  //           showMenu: index == 0,
  //           onMenuTap: () {
  //             _scaffoldKey.currentState?.openDrawer();
  //           },
  //         ),
  //         body: Stack(
  //           children: [
  //             _pages[index],
  //             if (index == 0)
  //               Positioned(
  //                 bottom: 20,
  //                 left: 0,
  //                 right: 0,
  //                 child: Center(
  //                   child: CustomFloatingButton(
  //                     label: "Sale | Invoice",
  //                     onTap: () {
  //                       Get.toNamed(AppRoutes.saleInvoice);
  //                     },
  //                   ),
  //                 ),
  //               ),
  //           ],
  //         ),
  //         bottomNavigationBar: BottomNavigationBar(
  //           currentIndex: index,
  //           backgroundColor: AppColors.lightestPrimary,
  //           onTap: _selectedIndexController.changeTab,
  //           type: BottomNavigationBarType.fixed,
  //           selectedItemColor: AppColors.primary,
  //           unselectedItemColor: AppColors.black,
  //           items: const [
  //             BottomNavigationBarItem(
  //               icon: Icon(LucideIcons.home),
  //               label: "Home",
  //             ),
  //             BottomNavigationBarItem(
  //               icon: Icon(LucideIcons.shoppingCart),
  //               label: "Orders",
  //             ),
  //             BottomNavigationBarItem(
  //               icon: Icon(LucideIcons.box),
  //               label: "Product",
  //             ),
  //             BottomNavigationBarItem(
  //               icon: Icon(Icons.subscriptions_outlined),
  //               label: "Social media",
  //             ),
  //             BottomNavigationBarItem(
  //               icon: Icon(LucideIcons.settings),
  //               label: "Setting",
  //             ),
  //           ],
  //         ),
  //       );
  //     }),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final drawerWidth = screenWidth * 0.75;
    final iconSize = screenWidth * 0.06;
    final fontSize = screenWidth * 0.04;
    final smallSpacing = screenHeight * 0.01;
    final hearderHight = screenHeight * 0.21;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Obx(() {
        final index = _selectedIndexController.selectedIndex.value;
        return Scaffold(
          key: _scaffoldKey,
          drawer: index == 0
              ? _buildDrawer(
            drawerWidth: drawerWidth,
            fontSize: fontSize,
            iconSize: iconSize,
            spacing: smallSpacing,
            hearderHight: hearderHight,
          )
              : null,
          appBar: CustomAppBar(
            title: _titles[index],
            showMenu: index == 0,
            onMenuTap: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),
          body: Stack(
            children: [
              _pages[index],
              if (index == 0)
                Positioned(
                  bottom: 15,
                  left: 0,
                  right: 0,
                  child: Center(
                    child:
                    // CustomFloatingButton(
                    //   label: "Sale | Invoice",
                    //   onTap: () {
                    //     Get.toNamed(AppRoutes.saleInvoice);
                    //   },
                    // ),
                    CustomFloatingButton(
                      label: "Sale | Invoice",
                      iconSize: MediaQuery.of(context).size.width * 0.05,
                      textSize: MediaQuery.of(context).size.width * 0.035,
                      padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.of(context).size.width * 0.04,
                        vertical: MediaQuery.of(context).size.width * 0.035,
                      ),
                      onTap: () {
                        Get.toNamed(AppRoutes.saleInvoice);
                      },
                    ),

                  ),
                ),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: index,
            backgroundColor: AppColors.lightestPrimary,
            onTap: _selectedIndexController.changeTab,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.black,
            items: [
              BottomNavigationBarItem(
                icon: Icon(index == 0 ? Icons.home_rounded : Icons.home_outlined),
                label: "Home",
              ),
              BottomNavigationBarItem(
                icon: Icon(index == 1 ? Icons.shopping_cart_rounded : Icons.shopping_cart_outlined),
                label: "Orders",
              ),
              BottomNavigationBarItem(
                icon: Icon(index == 2 ? LucideIcons.packageOpen : LucideIcons.box),
                label: "Product",
              ),
              BottomNavigationBarItem(
                icon: Icon(index == 3 ? Icons.subscriptions_rounded : Icons.subscriptions_outlined),
                label: "Social Media",
              ),
              BottomNavigationBarItem(
                icon: Icon(index == 4 ? Icons.settings_rounded : LucideIcons.settings),
                label: "Setting",
              ),
            ],
          ),
        );
      }),
    );
  }

  void _monitorConnectivity() {
    _subscription = Connectivity().onConnectivityChanged.listen((
        List<ConnectivityResult> results,
        ) {
      bool currentlyConnected = results.any(
            (r) => r != ConnectivityResult.none,
      );

      if (_isConnected != currentlyConnected) {
        _isConnected = currentlyConnected;
        if (!_isConnected) {
          _showNoInternetBottomSheet(
            message: "No Internet Connection",
            backgroundColor: Colors.red,
            autoDismiss: false,
          );
        } else {
          _showNoInternetBottomSheet(
            message: "Back Online",
            backgroundColor: Colors.green,
            autoDismiss: true,
          );
        }
      }
    });
  }
  Future<void> _requestPermissionsAndPrompt() async {
    await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();

    final isEnabled = await isBluetoothEnabled();
    if (!isEnabled && mounted) {
      await _showBluetoothEnableDialog();
    }
  }
  Future<bool> isBluetoothEnabled() async {
    const platform = MethodChannel('app.channel.shared.data');
    try {
      final bool result = await platform.invokeMethod('isBluetoothEnabled');
      return result;
    } on PlatformException catch (e) {
      debugPrint("Failed to check Bluetooth status: $e");
      return false;
    }
  }
  Future<void> _showBluetoothEnableDialog() async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Open Bluetooth"),
        content:
        const Text("This app needs Bluetooth access to print receipts."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
            },
            child: const Text("Deny"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop(); // Close dialog
              await openBluetoothSettings(); // Custom method
            },
            child: const Text("Allow"),
          ),
        ],
      ),
    );
  }

  Future<void> openBluetoothSettings() async {
    const platform = MethodChannel('app.channel.shared.data');
    try {
      await platform.invokeMethod('openBluetooth');
    } on PlatformException catch (e) {
      debugPrint("Failed to open Bluetooth settings: $e");
    }
  }

  void _showNoInternetBottomSheet({
    required String message,
    required Color backgroundColor,
    bool autoDismiss = false,
  }) {
    _noInternetSheetController?.close();
    _noInternetSheetController = null;
    _noInternetSheetController = _scaffoldKey.currentState?.showBottomSheet(
          (context) => Container(
        height: 20,
        color: backgroundColor,
        alignment: Alignment.center,
        child: Text(message, style: const TextStyle(color: Colors.white)),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
    );

    if (autoDismiss) {
      Future.delayed(const Duration(seconds: 2), () {
        _hideNoInternetBottomSheet();
      });
    }
  }

  void _hideNoInternetBottomSheet() {
    _noInternetSheetController?.close();
    _noInternetSheetController = null;
  }

  Future<UserData?> loadUserFromPrefs() async {
    final prefs = await SharedPreferencesService.getInstance();
    final userJson = prefs.getString(AppKeys.userData);
    if (userJson == null) return null;

    final Map<String, dynamic> jsonMap = jsonDecode(userJson);
    // print("Loaded User Data from SharedPreferences:");
    // jsonMap.forEach((key, value) {
    //   print("$key: $value");
    // });

    return UserData.fromJson(jsonMap);
  }

  // Widget _buildDrawer() {
  //   return Drawer(
  //     child: Column(
  //       children: [
  //         // Header
  //         FutureBuilder<UserData?>(
  //           future: loadUserFromPrefs(),
  //           builder: (context, snapshot) {
  //             if (snapshot.connectionState == ConnectionState.waiting) {
  //               return const DrawerHeader(
  //                 decoration: BoxDecoration(color: AppColors.primary),
  //                 child: Center(
  //                   child: CircularProgressIndicator(color: Colors.white),
  //                 ),
  //               );
  //             }
  //             final user = snapshot.data;
  //             return DrawerHeader(
  //               decoration: BoxDecoration(color: AppColors.primary),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Row(
  //                     children: [
  //                       CircleAvatar(
  //                         radius: 35,
  //                         backgroundColor: Colors.white,
  //                         backgroundImage: user?.logo != null
  //                             ? NetworkImage('${ApiConstants.ImageBaseUrl}/${user?.logo}')
  //                             : null,
  //                         child: user?.logo == null
  //                             ? Icon(Icons.store, color: AppColors.primary)
  //                             : null,
  //                       ),
  //                       SizedBox(width: 20,),
  //                       Expanded(
  //                         child: Column(
  //                           crossAxisAlignment: CrossAxisAlignment.start,
  //                           children: [
  //                           Text(
  //                             user?.name ?? '',
  //                             style: const TextStyle(color: Colors.white, fontSize: 16),
  //                           ),
  //                           Text(
  //                             user?.mobile != null ? "+91 ${user?.mobile}" : '',
  //                             style: const TextStyle(color: Colors.white70, fontSize: 12),
  //                           ),
  //                           Text(
  //                             user?.email ?? '',
  //                             style: const TextStyle(color: Colors.white70, fontSize: 12),
  //                           ),
  //                         ],)
  //                       ),
  //                     ],
  //                   ),
  //                   SizedBox(height: 10,),
  //                   Text(
  //                     user?.businessName ?? "My Store",
  //                     style: const TextStyle(
  //                       fontSize: 18,
  //                       color: Colors.white,
  //                       fontWeight: FontWeight.bold,
  //                     ),
  //                     maxLines: 1,
  //                     overflow: TextOverflow.ellipsis,
  //                   ),
  //                 ],
  //               ),
  //             );
  //           },
  //         ),
  //
  //         // Main List (Scrollable)
  //         Expanded(
  //           child: ListView(
  //             padding: EdgeInsets.zero,
  //             children: [
  //               const Padding(
  //                 padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  //                 child: Text(
  //                   "Reports",
  //                   style: TextStyle(
  //                     fontWeight: FontWeight.bold,
  //                     fontSize: 16,
  //                     color: AppColors.primary,
  //                   ),
  //                 ),
  //               ),
  //               _drawerTile(Icons.insert_chart, "Sales Report", () {
  //                 // Get.back();
  //                 Get.toNamed(AppRoutes.salesReport);
  //               }),
  //               _drawerTile(Icons.account_balance_wallet, "Cash Report", () {
  //                 Get.toNamed(AppRoutes.cashReport);
  //               }),
  //               _drawerTile(Icons.book_online, "Online Report", () {
  //                 Get.toNamed(AppRoutes.onlineReport);
  //               }),
  //               _drawerTile(Icons.receipt_long, "GST Report", () {
  //                 Get.toNamed(AppRoutes.gstReport);
  //               }),
  //               _drawerTile(Icons.subscriptions_rounded, "Subscription", () {
  //                 Get.toNamed(AppRoutes.subscribe);
  //               }),
  //             ],
  //           ),
  //         ),
  //
  //         // Divider and Logout Button (Always at Bottom)
  //         SafeArea(
  //           child: Column(
  //             children: [
  //               const Divider(color: AppColors.borderGrey,),
  //               ListTile(
  //                 leading: const Icon(Icons.logout, color: Colors.red),
  //                 title: const Text("Logout", style: TextStyle(color: Colors.red)),
  //                 onTap: () {
  //                   _showLogoutDialog(context);
  //                 },
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  Widget _buildDrawer({
    required double drawerWidth,
    required double fontSize,
    required double iconSize,
    required double spacing,
    required double hearderHight,
  }) {
    return SizedBox(
      width: drawerWidth,
      child: Drawer(
        child: Column(
          children: [
            FutureBuilder<UserData?>(
              future: loadUserFromPrefs(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const DrawerHeader(
                    decoration: BoxDecoration(color: AppColors.primary),
                    child: Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  );
                }
                final user = snapshot.data;
                return SizedBox(
                  height: hearderHight,
                  child: DrawerHeader(
                    decoration: const BoxDecoration(color: AppColors.primary),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: drawerWidth * 0.10,
                              backgroundColor: Colors.white,
                              backgroundImage: user?.logo != null
                                  ? NetworkImage('${ApiConstants.ImageBaseUrl}/${user?.logo}')
                                  : null,
                              child: user?.logo == null
                                  ? Icon(Icons.store, color: AppColors.primary, size: iconSize)
                                  : null,
                            ),
                            SizedBox(width: spacing),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(user?.name ?? '',
                                      style: TextStyle(color: Colors.white, fontSize: fontSize)),
                                  Text(
                                    user?.mobile != null ? "+91 ${user?.mobile}" : '',
                                    style: TextStyle(color: Colors.white70, fontSize: fontSize * 0.8),
                                  ),
                                  Text(
                                    user?.email ?? '',
                                    style: TextStyle(color: Colors.white70, fontSize: fontSize * 0.8),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: spacing),
                        Text(
                          user?.businessName ?? "My Store",
                          style: TextStyle(
                            fontSize: fontSize * 1.1,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            // List items
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: spacing, vertical: spacing / 1.5),
                    child: Text(
                      "Reports",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: fontSize * 1.1,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  _drawerTile(Icons.insert_chart, "Sales Report", () {
                    Get.toNamed(AppRoutes.salesReport);
                  }, iconSize, fontSize),
                  _drawerTile(Icons.account_balance_wallet, "Cash Report", () {
                    Get.toNamed(AppRoutes.cashReport);
                  }, iconSize, fontSize),
                  _drawerTile(Icons.book_online, "Online Report", () {
                    Get.toNamed(AppRoutes.onlineReport);
                  }, iconSize, fontSize),
                  _drawerTile(Icons.receipt_long, "GST Report", () {
                    Get.toNamed(AppRoutes.gstReport);
                  }, iconSize, fontSize),
                  _drawerTile(Icons.subscriptions_rounded, "Subscription", () {
                    Get.toNamed(AppRoutes.subscribe);
                  }, iconSize, fontSize),
                ],
              ),
            ),

            // Logout
            SafeArea(
              child: Column(
                children: [
                  const Divider(color: AppColors.borderGrey),
                  ListTile(
                    leading: Icon(Icons.logout, color: Colors.red, size: iconSize),
                    title: Text("Logout", style: TextStyle(color: Colors.red, fontSize: fontSize)),
                    onTap: () {
                      _showLogoutDialog(context);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    if (Platform.isIOS) {
      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text("Confirm Logout"),
          content: const Text("Are you sure you want to logout?"),
          actions: [
            CupertinoDialogAction(
              child: const Text("Cancel"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              child: const Text("Logout"),
              onPressed: () {
                Navigator.of(context).pop();
                _logoutController.logoutUser();
              },
            ),
          ],
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Confirm Logout"),
          content: const Text("Are you sure you want to logout?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _logoutController.logoutUser();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text("Logout"),
            ),
          ],
        ),
      );
    }
  }


  // Widget _drawerTile(IconData icon, String title, VoidCallback onTap) {
  //   return ListTile(
  //     leading: Icon(icon, color: AppColors.primary),
  //     title: Text(title),
  //     onTap: onTap,
  //   );
  // }

  Widget _drawerTile(
      IconData icon, String title, VoidCallback onTap, double iconSize, double fontSize) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: AppColors.primary, size: iconSize),
      title: Text(title, style: TextStyle(fontSize: fontSize)),
      onTap: onTap,
    );
  }

}
