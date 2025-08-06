class VerifyPaymentRequest {
  final String? orderId;
  final String? paymentId;
  final String? signatureId;

  VerifyPaymentRequest({
    this.orderId,
    this.paymentId,
    this.signatureId,
  });

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'paymentId': paymentId,
      'signatureId': signatureId,
    };
  }
}
