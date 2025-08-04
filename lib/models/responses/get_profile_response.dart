class GetProfileResponse {
  final bool status;
  final int statusCode;
  final String message;
  final UserProfileData? data;

  GetProfileResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    this.data,
  });

  factory GetProfileResponse.fromJson(Map<String, dynamic> json) {
    return GetProfileResponse(
      status: json['status'] ?? false,
      statusCode: json['statusCode'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null ? UserProfileData.fromJson(json['data']) : null,
    );
  }
}
class UserProfileData {
  final String id;
  final String name;
  final String businessName;
  final String mobile;
  final String email;
  final String gst;
  final String city;
  final String pincode;
  final String address;
  final String? image;
  final String? logo;
  final String? emailVerifiedAt;
  final int isProfileComplete;
  final int isAppActive;
  final int freeTrial;
  final String freeTrialExpiry;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserProfileData({
    required this.id,
    required this.name,
    required this.businessName,
    required this.mobile,
    required this.email,
    required this.gst,
    required this.city,
    required this.pincode,
    required this.address,
    this.image,
    this.logo,
    this.emailVerifiedAt,
    required this.isProfileComplete,
    required this.isAppActive,
    required this.freeTrial,
    required this.freeTrialExpiry,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory UserProfileData.fromJson(Map<String, dynamic> json) {
    return UserProfileData(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      businessName: json['businessName'] ?? '',
      mobile: json['mobile'] ?? '',
      email: json['email'] ?? '',
      gst: json['gst'] ?? '',
      city: json['city'] ?? '',
      pincode: json['pincode'] ?? '',
      address: json['address'] ?? '',
      image: json['image'],
      logo: json['logo'],
      emailVerifiedAt: json['email_verified_at'],
      isProfileComplete: json['isProfileComplete'] ?? 0,
      isAppActive: json['isAppActive'] ?? 0,
      freeTrial: json['freeTrial'] ?? 0,
      freeTrialExpiry: json['freeTrialExpiry'] ?? '',
      status: json['status'] ?? '',
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
    );
  }
}
