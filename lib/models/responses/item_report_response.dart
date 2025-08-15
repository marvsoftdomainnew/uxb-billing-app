class ItemReportResponse {
  final bool? status;
  final int? statusCode;
  final String? message;
  final List<SaleData>? data;

  ItemReportResponse({
    this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory ItemReportResponse.fromJson(Map<String, dynamic> json) {
    return ItemReportResponse(
      status: json['status'] as bool?,
      statusCode: json['statusCode'] as int?,
      message: json['message'] as String?,
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => SaleData.fromJson(e as Map<String, dynamic>))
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

class SaleData {
  final String? id;
  final String? orderId;
  final String? productId;
  final int? quantity;
  final String? amount;
  final String? totalAmount;
  final String? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Product? product;

  SaleData({
    this.id,
    this.orderId,
    this.productId,
    this.quantity,
    this.amount,
    this.totalAmount,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.product,
  });

  factory SaleData.fromJson(Map<String, dynamic> json) {
    return SaleData(
      id: json['id'] as String?,
      orderId: json['orderId'] as String?,
      productId: json['productId'] as String?,
      quantity: json['quantity'] as int?,
      amount: json['amount'] as String?,
      totalAmount: json['totalAmount'] as String?,
      status: json['status'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
      product: json['product'] != null
          ? Product.fromJson(json['product'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'productId': productId,
      'quantity': quantity,
      'amount': amount,
      'totalAmount': totalAmount,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'product': product?.toJson(),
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
  final DateTime? createdAt;
  final DateTime? updatedAt;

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
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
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
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
