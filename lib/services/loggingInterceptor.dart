import 'package:uxb/roots/routes.dart';
import 'package:uxb/services/sharedpreferences_service.dart';
import 'package:dio/dio.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart' hide FormData, Response;
import '../utils/logger.dart';
import '../utils/snackbar_util.dart';
import '../viewmodels/logout_controller.dart';

class LoggingInterceptor extends Interceptor {
  static bool isLoggingOut = false;
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    appLog("📤 REQUEST → ${options.method} ${options.uri}");
    appLog("🔸 Headers: ${options.headers}");
    if (options.data is FormData) {
      final formData = options.data as FormData;
      final fields = formData.fields.map((e) => "${e.key}: ${e.value}").join(', ');
      appLog("🔸 Form Fields: {$fields}");
    } else {
      appLog("🔸 Data: ${options.data}");
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    appLog("✅ RESPONSE ← ${response.statusCode} ${response.requestOptions.uri}");
    appLog("📦 Response Data: ${response.data}");
    super.onResponse(response, handler);
  }

  @override
  Future<void> onError(DioError err, ErrorInterceptorHandler handler) async {
    appLog("❌ ERROR ← ${err.response?.statusCode} ${err.requestOptions.uri}");
    appLog("💥 Error Message: ${err.message}");

    final response = err.response;
    final data = response?.data;
    final statusCode = response?.statusCode;

    if (statusCode == 400 && data is Map<String, dynamic>) {
      final message = data['message'] ?? 'Validation error';
      final errors = data['errors'];

      if (errors is Map<String, dynamic>) {
        final errorMessages = errors.entries.map((e) => e.value.toString()).join('\n');
        SnackbarUtil.showError("Validation Error", errorMessages);
      } else {
        SnackbarUtil.showError("Validation Error", message);
      }
    } else if (statusCode == 401) {
      if (!isLoggingOut) {
        isLoggingOut = true;
        final message = data?['message'] ?? 'Unauthorized access';
        appLog("🚫 401 Error Message: $message");
        SnackbarUtil.showError("Unauthorized", message);
        try {
          final prefs = await SharedPreferencesService.getInstance();
          await prefs.clear();
          await Get.offAllNamed(AppRoutes.login);
        } catch (e) {
          appLog("⚠️ Logout failed: $e");
        } finally {
          isLoggingOut = false;
        }
      }
      return;
    } else if (statusCode == 403) {
      final message = data?['message'] ?? 'Forbidden access';
      SnackbarUtil.showError("Forbidden", message);
    } else if (statusCode == 404) {
      final message = data?['message'] ?? 'Resource not found';
      SnackbarUtil.showError("Not Found", message);
    } else if (statusCode == 500 || statusCode == 502 || statusCode == 503) {
      final message = data?['message'] ?? 'Server error. Please try again later.';
      SnackbarUtil.showError("Server Error", message);
    } else {
      final message = data?['message'] ?? err.message ?? 'Something went wrong';
      SnackbarUtil.showError("Error", message);
    }

    appLog("📦 Error Response: ${response?.data}");
    super.onError(err, handler);
  }
}
