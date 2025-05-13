// class OtpVerificationResponse {
//   final bool? status;
//   final int? statusCode;
//   final String? message;
//   final OtpVerificationData? data;
//
//   OtpVerificationResponse({
//     this.status,
//     this.statusCode,
//     this.message,
//     this.data,
//   });
//
//   factory OtpVerificationResponse.fromJson(Map<String, dynamic> json) {
//     return OtpVerificationResponse(
//       status: json['status'],
//       statusCode: json['statusCode'],
//       message: json['message'],
//       data: json['data'] != null
//           ? OtpVerificationData.fromJson(json['data'])
//           : null,
//     );
//   }
// }
//
// class OtpVerificationData {
//   final String? token;
//   final UserModel? user;
//
//   OtpVerificationData({this.token, this.user});
//
//   factory OtpVerificationData.fromJson(Map<String, dynamic> json) {
//     return OtpVerificationData(
//       token: json['token'],
//       user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
//     );
//   }
// }
//
// class UserModel {
//   final String? id;
//   final String? name;
//   final String? restaurantName;
//   final String? mobile;
//   final String? email;
//   final String? city;
//   final String? pincode;
//   final String? address;
//   final String? image;
//   final String? emailVerifiedAt;
//   final int? isProfileComplete;
//   final String? status;
//   final String? createdAt;
//   final String? updatedAt;
//
//   UserModel({
//     this.id,
//     this.name,
//     this.restaurantName,
//     this.mobile,
//     this.email,
//     this.city,
//     this.pincode,
//     this.address,
//     this.image,
//     this.emailVerifiedAt,
//     this.isProfileComplete,
//     this.status,
//     this.createdAt,
//     this.updatedAt,
//   });
//
//   factory UserModel.fromJson(Map<String, dynamic> json) {
//     return UserModel(
//       id: json['id'],
//       name: json['name'],
//       restaurantName: json['restaurantName'],
//       mobile: json['mobile'],
//       email: json['email'],
//       city: json['city'],
//       pincode: json['pincode'],
//       address: json['address'],
//       image: json['image'],
//       emailVerifiedAt: json['email_verified_at'],
//       isProfileComplete: json['isProfileComplete'],
//       status: json['status'],
//       createdAt: json['created_at'],
//       updatedAt: json['updated_at'],
//     );
//   }
// }
class OtpVerificationResponse {
  final bool? status;
  final int? statusCode;
  final String? message;
  final OtpVerificationData? data;

  OtpVerificationResponse({
    this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory OtpVerificationResponse.fromJson(Map<String, dynamic> json) {
    return OtpVerificationResponse(
      status: json['status'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? OtpVerificationData.fromJson(json['data'])
          : null,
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

class OtpVerificationData {
  final String? token;
  final UserModel? user;

  OtpVerificationData({this.token, this.user});

  factory OtpVerificationData.fromJson(Map<String, dynamic> json) {
    return OtpVerificationData(
      token: json['token'],
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'user': user?.toJson(),
    };
  }
}

class UserModel {
  final String? id;
  final String? name;
  final String? restaurantName;
  final String? mobile;
  final String? email;
  final String? city;
  final String? pincode;
  final String? address;
  final String? image;
  final String? emailVerifiedAt;
  final int? isProfileComplete;
  final String? status;
  final String? createdAt;
  final String? updatedAt;

  UserModel({
    this.id,
    this.name,
    this.restaurantName,
    this.mobile,
    this.email,
    this.city,
    this.pincode,
    this.address,
    this.image,
    this.emailVerifiedAt,
    this.isProfileComplete,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      restaurantName: json['restaurantName'],
      mobile: json['mobile'],
      email: json['email'],
      city: json['city'],
      pincode: json['pincode'],
      address: json['address'],
      image: json['image'],
      emailVerifiedAt: json['email_verified_at'],
      isProfileComplete: json['isProfileComplete'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'restaurantName': restaurantName,
      'mobile': mobile,
      'email': email,
      'city': city,
      'pincode': pincode,
      'address': address,
      'image': image,
      'email_verified_at': emailVerifiedAt,
      'isProfileComplete': isProfileComplete,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
