class LogoutResponse<T> {
  final bool? status;
  final int? statusCode;
  final String? message;
  final T? data;

  LogoutResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    this.data,
  });

  factory LogoutResponse.fromJson(
      Map<String, dynamic> json,
      T Function(dynamic)? fromJsonT,
      ) {
    return LogoutResponse<T>(
      status: json['status'] ?? false,
      statusCode: json['statusCode'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null && fromJsonT != null ? fromJsonT(json['data']) : null,
    );
  }
}
