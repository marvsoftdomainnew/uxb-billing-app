class AddCategoryResponse {
  final bool? status;
  final int? statusCode;
  final String? message;
  final CategoryData? data;

  AddCategoryResponse({
    this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory AddCategoryResponse.fromJson(Map<String, dynamic> json) {
    return AddCategoryResponse(
      status: json['status'] as bool?,
      statusCode: json['statusCode'] as int?,
      message: json['message'] as String?,
      data: json['data'] != null ? CategoryData.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'status': status,
    'statusCode': statusCode,
    'message': message,
    'data': data?.toJson(),
  };
}

class CategoryData {
  final String? userId;
  final String? name;
  final String? image;
  final String? id;
  final String? createdAt;
  final String? updatedAt;

  CategoryData({
    this.userId,
    this.name,
    this.id,
    this.image,
    this.createdAt,
    this.updatedAt,
  });

  factory CategoryData.fromJson(Map<String, dynamic> json) {
    return CategoryData(
      userId: json['userId'] as String?,
      name: json['name'] as String?,
      image: json['image'],
      id: json['id'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'name': name,
    'image': image,
    'id': id,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}
