class OtpVerificationRequest {
  final int mobile;
  final int otp;

  OtpVerificationRequest({required this.mobile, required this.otp});

  Map<String, dynamic> toJson() => {
    "mobile": mobile,
    "otp": otp,
  };
}
