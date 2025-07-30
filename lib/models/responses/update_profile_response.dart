class UpdateProfileResponse {
  final bool? status;
  final int? statusCode;
  final String? message;
  final UserData? data;

  UpdateProfileResponse({
    this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory UpdateProfileResponse.fromJson(Map<String, dynamic> json) {
    return UpdateProfileResponse(
      status: json['status'] as bool?,
      statusCode: json['statusCode'] as int?,
      message: json['message'] as String?,
      data: json['data'] != null ? UserData.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'statusCode': statusCode,
      'message': message,
      'data': data?.toJson(),
    };
  }
}
class UserData {
  final String? id;
  final String? name;
  final String? businessName;
  final String? mobile;
  final String? email;
  final String? gst;
  final String? city;
  final String? pincode;
  final String? address;
  final String? image;
  final String? logo;
  final String? emailVerifiedAt;
  final bool? isProfileComplete;
  final String? status;
  final String? createdAt;
  final String? updatedAt;

  UserData({
    this.id,
    this.name,
    this.businessName,
    this.mobile,
    this.email,
    this.gst,
    this.city,
    this.pincode,
    this.address,
    this.image,
    this.logo,
    this.emailVerifiedAt,
    this.isProfileComplete,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'] as String?,
      name: json['name'] as String?,
      businessName: json['businessName'] as String?,
      mobile: json['mobile'] as String?,
      email: json['email'] as String?,
      gst: json['gst'] as String?,
      city: json['city'] as String?,
      pincode: json['pincode'] as String?,
      address: json['address'] as String?,
      image: json['image'] as String?,
      logo: json['logo'] as String?,
      emailVerifiedAt: json['email_verified_at'] as String?,
      isProfileComplete: json['isProfileComplete'] == true,
      status: json['status'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'businessName': businessName,
      'mobile': mobile,
      'email': email,
      'gst': gst,
      'city': city,
      'pincode': pincode,
      'address': address,
      'image': image,
      'logo': logo,
      'email_verified_at': emailVerifiedAt,
      'isProfileComplete': isProfileComplete,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
