class DasboardResponse {
  final bool status;
  final int? statusCode;
  final String? message;
  final DashboardData? data;

  DasboardResponse({
    required this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory DasboardResponse.fromJson(Map<String, dynamic> json) {
    return DasboardResponse(
      status: json['status'] ?? false,
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null ? DashboardData.fromJson(json['data']) : null,
    );
  }
}

class DashboardData {
  final int? product;
  final int? category;
  final int? order;
  final num? saleToday;
  final num? cash;
  final num? upi;
  final num? card;
  final int? kot; // Optional: not present in current response

  DashboardData({
    this.product,
    this.category,
    this.order,
    this.saleToday,
    this.cash,
    this.upi,
    this.card,
    this.kot,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      product: json['product'],
      category: json['category'],
      order: json['order'],
      saleToday: json['saleToday'],
      cash: json['cash'],
      upi: json['upi'],
      card: json['card'],
      kot: json['kot'], // Optional, will be null if not present
    );
  }
}
