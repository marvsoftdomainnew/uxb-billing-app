class CompleteOrderRequest {
  final String paymentMode;

  CompleteOrderRequest({required this.paymentMode});

  Map<String, dynamic> toJson() => {
    'paymentMode': paymentMode,
  };

  factory CompleteOrderRequest.fromJson(Map<String, dynamic> json) {
    return CompleteOrderRequest(
      paymentMode: json['paymentMode'] ?? '',
    );
  }
}
