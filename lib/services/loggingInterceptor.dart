import 'package:dio/dio.dart';
import '../utils/logger.dart';
import '../utils/snackbar_util.dart';

class LoggingInterceptor extends Interceptor {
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
  void onError(DioError err, ErrorInterceptorHandler handler) {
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
      final message = data?['message'] ?? 'Unauthorized access';
      appLog("🚫 401 Error Message: $message");
      SnackbarUtil.showError("Unauthorized", message);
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
      // Fallback for other unhandled errors
      final message = data?['message'] ?? err.message ?? 'Something went wrong';
      SnackbarUtil.showError("Error", message);
    }

    appLog("📦 Error Response: ${response?.data}");
    super.onError(err, handler);
  }



}
