class UpdateProductResponse {
  final bool status;
  final int statusCode;
  final String message;
  final ProductData? data;

  UpdateProductResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    this.data,
  });

  factory UpdateProductResponse.fromJson(Map<String, dynamic> json) {
    return UpdateProductResponse(
      status: json['status'] == true, // ensures boolean
      statusCode: json['statusCode'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null ? ProductData.fromJson(json['data']) : null,
    );
  }
}

class ProductData {
  final String id;
  final String userId;
  final String categoryId;
  final String name;
  final double price;
  final String unit;
  final String? description;
  final String? image;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductData({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.name,
    required this.price,
    required this.unit,
    this.description,
    this.image,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProductData.fromJson(Map<String, dynamic> json) {
    return ProductData(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      categoryId: json['categoryId'] ?? '',
      name: json['name'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      unit: json['unit'] ?? '',
      description: json['description'],
      image: json['image'],
      status: json['status'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
