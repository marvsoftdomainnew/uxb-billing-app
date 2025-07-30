class GetCategoryResponse {
  final bool? status;
  final int? statusCode;
  final String? message;
  final List<CategoryModel>? data;

  GetCategoryResponse({
    this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory GetCategoryResponse.fromJson(Map<String, dynamic> json) {
    return GetCategoryResponse(
      status: json['status'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null
          ? List<CategoryModel>.from(
          json['data'].map((item) => CategoryModel.fromJson(item)))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'statusCode': statusCode,
      'message': message,
      'data': data?.map((item) => item.toJson()).toList(),
    };
  }
}

class CategoryModel {
  final String? id;
  final String? userId;
  final String? name;
  final String? image;
  final String? status;
  final String? createdAt;
  final String? updatedAt;
  final int? productCount;

  CategoryModel({
    this.id,
    this.userId,
    this.name,
    this.image,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.productCount,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'],
      userId: json['userId'],
      name: json['name'],
      image: json['image'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      productCount: json['product_count'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'image': image,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'product_count': productCount,
    };
  }
}
