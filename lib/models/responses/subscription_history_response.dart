class SubscriptionHistoryResponse {
  final bool? status;
  final int? statusCode;
  final String? message;
  final List<SubscriptionData>? data;

  SubscriptionHistoryResponse({
    this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory SubscriptionHistoryResponse.fromJson(Map<String, dynamic> json) {
    return SubscriptionHistoryResponse(
      status: json['status'] as bool?,
      statusCode: json['statusCode'] as int?,
      message: json['message'] as String?,
      data: (json['data'] as List<dynamic>?)
          ?.map((item) => SubscriptionData.fromJson(item))
          .toList(),
    );
  }
}

class SubscriptionData {
  final String? id;
  final String? transactionId;
  final String? pricingId;
  final String? userId;
  final int? duration;
  final String? activateAt;
  final String? expireAt;
  final String? status;
  final String? createdAt;
  final String? updatedAt;

  SubscriptionData({
    this.id,
    this.transactionId,
    this.pricingId,
    this.userId,
    this.duration,
    this.activateAt,
    this.expireAt,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory SubscriptionData.fromJson(Map<String, dynamic> json) {
    return SubscriptionData(
      id: json['id'] as String?,
      transactionId: json['transactionId'] as String?,
      pricingId: json['pricingId'] as String?,
      userId: json['userId'] as String?,
      duration: json['duration'] as int?,
      activateAt: json['activate_at'] as String?,
      expireAt: json['expire_at'] as String?,
      status: json['status'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }
}
