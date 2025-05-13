class LoginRequest {
  final int mobile;

  LoginRequest({required this.mobile});

  Map<String, dynamic> toJson() {
    return {"mobile": mobile};
  }
}
