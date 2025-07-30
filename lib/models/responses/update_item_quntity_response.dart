class UpdateItemQuntityResponse {
  final bool? status;
  final int? statusCode;
  final String? message;
  final UpdatedOrderItemData? data;

  UpdateItemQuntityResponse({
    this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory UpdateItemQuntityResponse.fromJson(Map<String, dynamic> json) {
    return UpdateItemQuntityResponse(
      status: json['status'] as bool?,
      statusCode: json['statusCode'] as int?,
      message: json['message'] as String?,
      data: json['data'] != null
          ? UpdatedOrderItemData.fromJson(json['data'])
          : null,
    );
  }
}

class UpdatedOrderItemData {
  final String? id;
  final String? orderId;
  final String? productId;
  final int? quantity;
  final String? amount;
  final String? discount;
  final String? gst;
  final num? totalAmount;
  final String? status;
  final String? createdAt;
  final String? updatedAt;

  UpdatedOrderItemData({
    this.id,
    this.orderId,
    this.productId,
    this.quantity,
    this.amount,
    this.discount,
    this.gst,
    this.totalAmount,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory UpdatedOrderItemData.fromJson(Map<String, dynamic> json) {
    return UpdatedOrderItemData(
      id: json['id'] as String?,
      orderId: json['orderId'] as String?,
      productId: json['productId'] as String?,
      quantity: json['quantity'] as int?,
      amount: json['amount']?.toString(),
      discount: json['discount']?.toString(),
      gst: json['gst']?.toString(),
      totalAmount: json['totalAmount'] as num?,
      status: json['status'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }
}
