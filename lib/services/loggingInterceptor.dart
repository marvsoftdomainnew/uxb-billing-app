import 'package:dio/dio.dart';
import '../utils/logger.dart';

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    appLog("📤 REQUEST → ${options.method} ${options.uri}");
    appLog("🔸 Headers: ${options.headers}");
    appLog("🔸 Data: ${options.data}");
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
    appLog("📦 Error Response: ${err.response?.data}");
    super.onError(err, handler);
  }
}
