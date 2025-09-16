import 'package:uxb/views/category/add_category_screen.dart';
import 'package:uxb/views/profile/complete_profile_screen.dart';
import 'package:uxb/views/order/customer_details_screen.dart';
import 'package:uxb/views/order/order_details_screen.dart';
import 'package:uxb/views/reports/item_report_screen.dart';
import 'package:uxb/views/setting/settings_screen.dart';
import 'package:uxb/splashscreen.dart';
import 'package:uxb/views/subscriptions/subscription_history_screen.dart';
import 'package:uxb/views/subscriptions/subscription_screen.dart';
import 'package:uxb/views/product/add_product_screen.dart';
import 'package:uxb/views/auth/login_screen.dart';
import 'package:uxb/views/auth/otp_verification_screen.dart';
import 'package:uxb/views/dashboard/dashboard_screen.dart';
import 'package:uxb/views/dashboard/home/home_screen.dart';
import 'package:uxb/views/order/order_summary_screen.dart';
import 'package:uxb/views/product/product_screen.dart';
import 'package:uxb/views/dashboard/reports_screen.dart';
import 'package:uxb/views/profile/profile_screen.dart';
import 'package:uxb/views/reports/cash_report_screen.dart';
import 'package:uxb/views/reports/gst_report_screen.dart';
import 'package:uxb/views/reports/kot_report_screen.dart';
import 'package:uxb/views/reports/online_report_screen.dart';
import 'package:uxb/views/sale%20and%20invoice/sale_invoice_screen.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';
import '../views/order/order_screen.dart';
import '../views/reports/seles_report_screen.dart';

class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const otpVerification = '/otpVerification';
  static const dashboard = '/dashboard';
  static const home = '/home';
  static const product = '/product';
  static const reports = '/reports';
  static const addCategory = '/addCategory';
  static const addProduct = '/addProduct';
  static const saleInvoice = '/saleInvoice';
  static const orderSummaryScreen = '/orderSummaryScreen';
  static const order = '/order';
  static const customerDetail = '/customerDetail';
  static const completeProfile = '/completeProfile';
  static const salesReport = '/salesReport';
  static const cashReport = '/cashReport';
  static const onlineReport = '/onlineReport';
  static const kotReport = '/kotReport';
  // static const gstReport = '/gstReport';
  static const itemReport = '/itemReport';
  static const subscribe = '/subscribe';
  static const profile = '/profile';
  static const orderDetail = '/orderDetail';
  // static const settings = '/settings';
  static const subscriptionHistory = '/subscriptionHistory';


  static const _defaultTransition = Transition.cupertino;
  static const _transitionDuration = Duration(milliseconds: 500);

  static GetPage _buildPage({
    required String name,
    required GetPageBuilder page,
  }) {
    return GetPage(
      name: name,
      page: page,
      transition: _defaultTransition,
      transitionDuration: _transitionDuration,
    );
  }

  static List<GetPage> getRoutes() {
    return [
      _buildPage(name: splash, page: () => SplashScreen()),
      _buildPage(name: login, page: () => LoginScreen()),
      _buildPage(name: otpVerification, page: () => OtpVerificationScreen()),
      _buildPage(name: dashboard, page: () => DashboardScreen()),
      _buildPage(name: home, page: () => HomeScreen()),
      _buildPage(name: product, page: () => ProductScreen()),
      _buildPage(name: reports, page: () => ReportsScreen()),
      _buildPage(name: addCategory, page: () => AddCategoryScreen()),
      _buildPage(name: addProduct, page: () => AddProductScreen()),
      _buildPage(name: saleInvoice, page: () => SaleInvoiceScreen()),
      _buildPage(name: orderSummaryScreen, page: () => OrderSummaryScreen()),
      _buildPage(name: order, page: () => OrderScreen()),
      _buildPage(name: customerDetail, page: () => CustomerDetailsScreen()),
      _buildPage(name: completeProfile, page: () => CompleteProfileScreen()),
      _buildPage(name: salesReport, page: () => SalesReportScreenNew()),
      _buildPage(name: cashReport, page: () => CashReportScreen()),
      _buildPage(name: onlineReport, page: () => OnlineReportScreen()),
      _buildPage(name: kotReport, page: () => KOTReportScreen()),
      // _buildPage(name: gstReport, page: () => GSTReportScreen()),
      _buildPage(name: itemReport, page: () => ItemReportScreen()),
      _buildPage(name: subscribe, page: () => SubscriptionScreen()),
      _buildPage(name: profile, page: () => ProfileScreen()),
      _buildPage(name: orderDetail, page: () => OrderDetailsScreen()),
      // _buildPage(name: settings, page: () => SettingsScreen()),
      _buildPage(name: subscriptionHistory, page: () => SubscriptionHistoryScreen()),
    ];
  }
}
