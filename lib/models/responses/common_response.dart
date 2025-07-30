class CommonResponse {
  final bool status;
  final int statusCode;
  final String message;
  final dynamic data;

  CommonResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    this.data,
  });

  factory CommonResponse.fromJson(Map<String, dynamic> json) {
    return CommonResponse(
      status: json['status'] ?? false,
      statusCode: json['statusCode'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'], // Can be null
    );
  }
}
