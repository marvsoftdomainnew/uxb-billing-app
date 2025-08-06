class CreateOrderPaymetnResponse {
  final bool? status;
  final int? statusCode;
  final String? message;
  final OrderData? data;

  CreateOrderPaymetnResponse({
    this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory CreateOrderPaymetnResponse.fromJson(Map<String, dynamic> json) {
    return CreateOrderPaymetnResponse(
      status: json['status'] as bool?,
      statusCode: json['statusCode'] as int?,
      message: json['message'] as String?,
      data: json['data'] != null ? OrderData.fromJson(json['data']) : null,
    );
  }
}

class OrderData {
  final String? userId;
  final String? pricingId;
  final String? orderNo;
  final String? rzpOrderId;
  final String? pricingAmount;
  final String? pricingDiscount;
  final int? pricingDiscountAmount;
  final String? pricingGst;
  final int? pricingGstAmount;
  final int? pricingTotalAmount;
  final String? id;
  final String? updatedAt;
  final String? createdAt;

  OrderData({
    this.userId,
    this.pricingId,
    this.orderNo,
    this.rzpOrderId,
    this.pricingAmount,
    this.pricingDiscount,
    this.pricingDiscountAmount,
    this.pricingGst,
    this.pricingGstAmount,
    this.pricingTotalAmount,
    this.id,
    this.updatedAt,
    this.createdAt,
  });

  factory OrderData.fromJson(Map<String, dynamic> json) {
    return OrderData(
      userId: json['userId'] as String?,
      pricingId: json['pricingId'] as String?,
      orderNo: json['orderNo'] as String?,
      rzpOrderId: json['rzpOrderId'] as String?,
      pricingAmount: json['pricingAmount'] as String?,
      pricingDiscount: json['pricingDiscount'] as String?,
      pricingDiscountAmount: json['pricingDiscountAmount'] as int?,
      pricingGst: json['pricingGst'] as String?,
      pricingGstAmount: json['pricingGstAmount'] as int?,
      pricingTotalAmount: json['pricingTotalAmount'] as int?,
      id: json['id'] as String?,
      updatedAt: json['updated_at'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }
}
