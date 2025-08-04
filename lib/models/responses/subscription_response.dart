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
  final String? renewPrice;
  final String? discount;
  final String? gst;
  final String? description;

  SubscriptionModel({
    this.id,
    this.name,
    this.duration,
    this.renewPrice,
    this.discount,
    this.gst,
    this.description,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id'],
      name: json['name'],
      duration: json['duration'],
      renewPrice: json['renewPrice'],
      discount: json['discount'],
      gst: json['gst'],
      description: json['description'],
    );
  }
}
