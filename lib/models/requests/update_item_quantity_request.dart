class UpdateItemQuantityRequest {
  final int quantity;

  UpdateItemQuantityRequest({required this.quantity});

  Map<String, dynamic> toJson() {
    return {
      'quantity': quantity,
    };
  }

  factory UpdateItemQuantityRequest.fromJson(Map<String, dynamic> json) {
    return UpdateItemQuantityRequest(
      quantity: json['quantity'],
    );
  }
}
