class GetProductResponse {
  final bool? status;
  final int? statusCode;
  final String? message;
  final List<Product>? data;

  GetProductResponse({
    this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory GetProductResponse.fromJson(Map<String, dynamic> json) {
    return GetProductResponse(
      status: json['status'] as bool?,
      statusCode: json['statusCode'] as int?,
      message: json['message'] as String?,
      data: (json['data'] as List<dynamic>?)
          ?.map((item) => Product.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'statusCode': statusCode,
      'message': message,
      'data': data?.map((e) => e.toJson()).toList(),
    };
  }
}
class Product {
  final String? id;
  final String? userId;
  final String? categoryId;
  final String? name;
  final String? price;
  final String? unit;
  final String? description;
  final String? image;
  final String? status;
  final String? createdAt;
  final String? updatedAt;

  Product({
    this.id,
    this.userId,
    this.categoryId,
    this.name,
    this.price,
    this.unit,
    this.description,
    this.image,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String?,
      userId: json['userId'] as String?,
      categoryId: json['categoryId'] as String?,
      name: json['name'] as String?,
      price: json['price'] as String?,
      unit: json['unit'] as String?,
      description: json['description'] as String?,
      image: json['image'] as String?,
      status: json['status'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'categoryId': categoryId,
      'name': name,
      'price': price,
      'unit': unit,
      'description': description,
      'image': image,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

