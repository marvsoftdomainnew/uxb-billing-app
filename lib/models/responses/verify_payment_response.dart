class VerifyPaymentResponse {
  final bool? status;
  final int? statusCode;
  final String? message;
  final dynamic data;
  VerifyPaymentResponse({
    this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory VerifyPaymentResponse.fromJson(Map<String, dynamic> json) {
    return VerifyPaymentResponse(
      status: json['status'] as bool?,
      statusCode: json['statusCode'] as int?,
      message: json['message'] as String?,
      data: json['data'],
    );
  }
}
