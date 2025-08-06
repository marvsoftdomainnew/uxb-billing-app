import 'package:billing_app/constants/api_constants.dart';
import 'package:dio/dio.dart';
import 'loggingInterceptor.dart';

class ApiService {
  ApiService._internal() {
    _dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
    _dio.interceptors.add(LoggingInterceptor());
  }

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio _dio;

  Dio get dio => _dio;

  Options _getOptionsWithAuthorization({String? token, required String contentType}) {
    return Options(
      headers: {
        if (token != null) 'Authorization': 'Bearer $token',
        'Content-Type': contentType,
      },
    );
  }


  Future<Response> post(String path, {dynamic data, String? token, bool isMultipart = false}) async {
    try {
      return await _dio.post(
        path,
        data: data,
        options: _getOptionsWithAuthorization(
          token: token,
          contentType: isMultipart ? 'multipart/form-data' : 'application/json',
        ),
      );
    } on DioError catch (e) {
      rethrow;
    }
  }



  Future<Response> get(String path, {Map<String, dynamic>? queryParameters, String? token}) async {
    try {
      return await _dio.get(
        path,
        queryParameters: queryParameters,
        options: _getOptionsWithAuthorization(token: token, contentType: 'application/json'),
      );
    } on DioError catch (e) {
      rethrow;
    }
  }

  Future<Response> put(String path, {Map<String, dynamic>? data, String? token}) async {
    try {
      return await _dio.put(
        path,
        data: data,
        options: _getOptionsWithAuthorization(token: token, contentType:'application/json',),
      );
    } on DioError catch (e) {
      rethrow;
    }
  }

  Future<Response> patch(String path, {Map<String, dynamic>? data, String? token}) async {
    try {
      return await _dio.patch(
        path,
        data: data,
        options: _getOptionsWithAuthorization(token: token, contentType: 'application/json'),
      );
    } on DioError catch (e) {
      rethrow;
    }
  }

  Future<Response> delete(String path, {Map<String, dynamic>? data, String? token}) async {
    try {
      return await _dio.delete(
        path,
        data: data,
        options: _getOptionsWithAuthorization(token: token, contentType: 'application/json'),
      );
    } on DioError catch (e) {
      rethrow;
    }
  }
}

// import 'package:billing_app/constants/api_constants.dart';
// import 'package:dio/dio.dart';
// import 'loggingInterceptor.dart';
//
// class ApiService {
//   static const String _staticToken = '4|vy4utiTYR2n1gGgsHYjh1MI5cFlzgH7lzeG6QYOc4b9aca6a';
//
//   ApiService._internal() {
//     _dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
//     _dio.interceptors.add(LoggingInterceptor());
//   }
//
//   static final ApiService _instance = ApiService._internal();
//   factory ApiService() => _instance;
//
//   late final Dio _dio;
//
//   Dio get dio => _dio;
//
//   Options _getOptionsWithAuthorization({
//     String? token,
//     required String contentType,
//   }) {
//     final authToken = _staticToken ?? _staticToken; // use static token by default
//     return Options(
//       headers: {
//         'Authorization': 'Bearer $authToken',
//         'Content-Type': contentType,
//       },
//     );
//   }
//
//   Future<Response> post(
//       String path, {
//         dynamic data,
//         String? token,
//         bool isMultipart = false,
//       }) async {
//     try {
//       return await _dio.post(
//         path,
//         data: data,
//         options: _getOptionsWithAuthorization(
//           token: token,
//           contentType: isMultipart ? 'multipart/form-data' : 'application/json',
//         ),
//       );
//     } on DioError catch (e) {
//       rethrow;
//     }
//   }
//
//   Future<Response> get(
//       String path, {
//         Map<String, dynamic>? queryParameters,
//         String? token,
//       }) async {
//     try {
//       return await _dio.get(
//         path,
//         queryParameters: queryParameters,
//         options: _getOptionsWithAuthorization(
//           token: token,
//           contentType: 'application/json',
//         ),
//       );
//     } on DioError catch (e) {
//       rethrow;
//     }
//   }
//
//   Future<Response> put(
//       String path, {
//         Map<String, dynamic>? data,
//         String? token,
//       }) async {
//     try {
//       return await _dio.put(
//         path,
//         data: data,
//         options: _getOptionsWithAuthorization(
//           token: token,
//           contentType: 'application/json',
//         ),
//       );
//     } on DioError catch (e) {
//       rethrow;
//     }
//   }
//
//   Future<Response> patch(
//       String path, {
//         Map<String, dynamic>? data,
//         String? token,
//       }) async {
//     try {
//       return await _dio.patch(
//         path,
//         data: data,
//         options: _getOptionsWithAuthorization(
//           token: token,
//           contentType: 'application/json',
//         ),
//       );
//     } on DioError catch (e) {
//       rethrow;
//     }
//   }
//
//   Future<Response> delete(
//       String path, {
//         Map<String, dynamic>? data,
//         String? token,
//       }) async {
//     try {
//       return await _dio.delete(
//         path,
//         data: data,
//         options: _getOptionsWithAuthorization(
//           token: token,
//           contentType: 'application/json',
//         ),
//       );
//     } on DioError catch (e) {
//       rethrow;
//     }
//   }
// }
