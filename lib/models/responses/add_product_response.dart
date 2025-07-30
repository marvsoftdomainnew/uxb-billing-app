class AddProductResponse {
  final bool? status;
  final int? statusCode;
  final String? message;
  final ProductData? data;

  AddProductResponse({
    this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory AddProductResponse.fromJson(Map<String, dynamic> json) {
    return AddProductResponse(
      status: json['status'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null ? ProductData.fromJson(json['data']) : null,
    );
  }
}

class ProductData {
  final String? id;
  final String? name;
  final num? price;
  final String? unit;
  final String? description;
  final String? userId;
  final String? categoryId;
  final String? image;
  final String? createdAt;
  final String? updatedAt;

  ProductData({
    this.id,
    this.name,
    this.price,
    this.unit,
    this.description,
    this.userId,
    this.categoryId,
    this.image,
    this.createdAt,
    this.updatedAt,
  });

  factory ProductData.fromJson(Map<String, dynamic> json) {
    return ProductData(
      id: json['id'],
      name: json['name'],
      price: num.tryParse(json['price'].toString()),
      unit: json['unit'],
      description: json['description'],
      userId: json['userId'],
      categoryId: json['categoryId'],
      image: json['image'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}

