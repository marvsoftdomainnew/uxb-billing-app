class SubscriptionResponse {
  final bool? status;
  final int? statusCode;
  final String? message;
  final List<SubscriptionModel>? data;

  SubscriptionResponse({
    this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory SubscriptionResponse.fromJson(Map<String, dynamic> json) {
    return SubscriptionResponse(
      status: json['status'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? List<SubscriptionModel>.from(
          json['data'].map((x) => SubscriptionModel.fromJson(x)))
          : null,
    );
  }
}


class SubscriptionModel {
  final String? id;
  final String? name;
  final String? duration;
  final String? price;
  final String? discount;
  final String? gst;
  final String? description;
  final String? status;
  final String? createdAt;
  final String? updatedAt;

  SubscriptionModel({
    this.id,
    this.name,
    this.duration,
    this.price,
    this.discount,
    this.gst,
    this.description,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id'],
      name: json['name'],
      duration: json['duration'],
      price: json['price'],
      discount: json['discount'],
      gst: json['gst'],
      description: json['description'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
