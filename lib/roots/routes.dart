import 'package:billing_app/views/auth/login_screen.dart';
import 'package:billing_app/views/auth/otp_verification_screen.dart';
import 'package:billing_app/views/dashboard_screen.dart';
import 'package:billing_app/views/day_book_report_screen.dart';
import 'package:billing_app/views/home_screen.dart';
import 'package:billing_app/views/inventory_screen.dart';
import 'package:billing_app/views/reports_screen.dart';
import 'package:billing_app/views/sale%20and%20invoice/sale_report_screen.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';

class AppRoutes {
  static const login = '/login';
  static const otpVerification = '/otpVerification';
  static const dashboard = '/dashboard';
  static const home = '/home';
  static const inventory = '/inventory';
  static const dayBookreport = '/dayBookreport';
  static const reports = '/reports';
  static const saleReports = '/saleReports';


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
      _buildPage(name: login, page: () => LoginScreen()),
      _buildPage(name: otpVerification, page: () => OtpVerificationScreen()),
      _buildPage(name: dashboard, page: () => DashboardScreen()),
      _buildPage(name: home, page: () => HomeScreen()),
      _buildPage(name: inventory, page: () => InventoryScreen()),
      _buildPage(name: dayBookreport, page: () => DayBookReportScreen()),
      _buildPage(name: reports, page: () => ReportsScreen()),
      _buildPage(name: saleReports, page: () => SaleReportScreen()),
    ];
  }
}
