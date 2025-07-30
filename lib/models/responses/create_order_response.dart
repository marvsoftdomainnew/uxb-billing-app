class CreateOrderResponse {
  final bool status;
  final int statusCode;
  final String message;
  final OrderData? data;

  CreateOrderResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    this.data,
  });

  factory CreateOrderResponse.fromJson(Map<String, dynamic> json) {
    return CreateOrderResponse(
      status: json['status'] ?? false,
      statusCode: json['statusCode'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null ? OrderData.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'statusCode': statusCode,
      'message': message,
      'data': data?.toJson(),
    };
  }
}

class OrderData {
  final String? userId;
  final String? orderNo;
  final String? customerName;
  final String? customerMobile;
  final double? amount;
  final String? discount;
  final String? cgst;
  final String? sgst;
  final double? totalAmount;
  final String? id;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  OrderData({
    this.userId,
    this.orderNo,
    this.customerName,
    this.customerMobile,
    this.amount,
    this.discount,
    this.cgst,
    this.sgst,
    this.totalAmount,
    this.id,
    this.createdAt,
    this.updatedAt,
  });

  factory OrderData.fromJson(Map<String, dynamic> json) {
    return OrderData(
      userId: json['userId'],
      orderNo: json['orderNo'],
      customerName: json['customerName'],
      customerMobile: json['customerMobile'],
      amount: (json['amount'] as num?)?.toDouble(),
      discount: json['discount']?.toString(),
      cgst: json['cgst']?.toString(),
      sgst: json['sgst']?.toString(),
      totalAmount: (json['totalAmount'] as num?)?.toDouble(),
      id: json['id'],
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'orderNo': orderNo,
      'customerName': customerName,
      'customerMobile': customerMobile,
      'amount': amount,
      'discount': discount,
      'cgst': cgst,
      'sgst': sgst,
      'totalAmount': totalAmount,
      'id': id,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

