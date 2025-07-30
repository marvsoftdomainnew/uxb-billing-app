class GetOrderResponse {
  final bool status;
  final int statusCode;
  final String message;
  final List<OrderData>? data; // Nullable list

  GetOrderResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    this.data,
  });

  factory GetOrderResponse.fromJson(Map<String, dynamic> json) {
    return GetOrderResponse(
      status: json['status'] ?? false,
      statusCode: json['statusCode'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? List<OrderData>.from(json['data'].map((x) => OrderData.fromJson(x)))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'statusCode': statusCode,
      'message': message,
      'data': data?.map((x) => x.toJson()).toList(),
    };
  }
}

class OrderData {
  final String id;
  final String userId;
  final String orderNo;
  final String? customerName;
  final String? customerMobile;
  final String discount;
  final String sgst;
  final String cgst;
  final String amount;
  final String serviceCharge;
  final String totalAmount;
  final String paymentMode;
  final int isKot;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrderData({
    required this.id,
    required this.userId,
    required this.orderNo,
    this.customerName,
    this.customerMobile,
    required this.discount,
    required this.sgst,
    required this.cgst,
    required this.amount,
    required this.serviceCharge,
    required this.totalAmount,
    required this.paymentMode,
    required this.isKot,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderData.fromJson(Map<String, dynamic> json) {
    return OrderData(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      orderNo: json['orderNo'] ?? '',
      customerName: json['customerName'],
      customerMobile: json['customerMobile'],
      discount: json['discount'] ?? '0.00',
      sgst: json['sgst'] ?? '0.00',
      cgst: json['cgst'] ?? '0.00',
      amount: json['amount'] ?? '0.00',
      serviceCharge: json['serviceCharge'] ?? '0.00',
      totalAmount: json['totalAmount'] ?? '0.00',
      paymentMode: json['paymentMode'] ?? '',
      isKot: json['isKot'] ?? 0,
      status: json['status'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'orderNo': orderNo,
      'customerName': customerName,
      'customerMobile': customerMobile,
      'discount': discount,
      'sgst': sgst,
      'cgst': cgst,
      'amount': amount,
      'serviceCharge': serviceCharge,
      'totalAmount': totalAmount,
      'paymentMode': paymentMode,
      'isKot': isKot,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

