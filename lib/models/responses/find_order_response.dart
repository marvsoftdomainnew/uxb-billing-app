class FindOrderResponse {
  final bool? status;
  final int? statusCode;
  final String? message;
  final OrderData? data;

  FindOrderResponse({
    this.status,
    this.statusCode,
    this.message,
    this.data,
  });

  factory FindOrderResponse.fromJson(Map<String, dynamic> json) {
    return FindOrderResponse(
      status: json['status'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: json['data'] != null ? OrderData.fromJson(json['data']) : null,
    );
  }
}
class OrderData {
  final String? id;
  final String? userId;
  final String? orderNo;
  final String? customerName;
  final String? customerMobile;
  final String? discount;
  final String? cgst;
  final String? sgst;
  final String? serviceCharge;
  final String? amount;
  final String? totalAmount;
  final String? paymentMode;
  final String? status;
  final String? createdAt;
  final String? updatedAt;
  final List<OrderItem>? orderItems;

  OrderData({
    this.id,
    this.userId,
    this.orderNo,
    this.customerName,
    this.customerMobile,
    this.discount,
    this.cgst,
    this.sgst,
    this.serviceCharge,
    this.amount,
    this.totalAmount,
    this.paymentMode,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.orderItems,
  });

  factory OrderData.fromJson(Map<String, dynamic> json) {
    return OrderData(
      id: json['id'],
      userId: json['userId'],
      orderNo: json['orderNo'],
      customerName: json['customerName'],
      customerMobile: json['customerMobile'],
      discount: json['discount'],
      cgst: json['cgst'],
      sgst: json['sgst'],
      serviceCharge: json['serviceCharge'],
      amount: json['amount'],
      totalAmount: json['totalAmount'],
      paymentMode: json['paymentMode'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      orderItems: (json['order_items'] as List<dynamic>?)
          ?.map((item) => OrderItem.fromJson(item))
          .toList(),
    );
  }
}


class OrderItem {
  final String? id;
  final String? orderId;
  final String? productId;
  final int? quantity;
  final String? amount;
  final String? totalAmount;
  final String? status;
  final String? createdAt;
  final String? updatedAt;
  final Product? product;

  OrderItem({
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

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      orderId: json['orderId'],
      productId: json['productId'],
      quantity: json['quantity'],
      amount: json['amount'],
      totalAmount: json['totalAmount'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      product: json['product'] != null ? Product.fromJson(json['product']) : null,
    );
  }
}

class Product {
  final String? id;
  final String? name;
  final String? price;
  final String? image;

  Product({
    this.id,
    this.name,
    this.price,
    this.image,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String?,
      name: json['name'] as String?,
      price: json['price'] as String?,
      image: json['image'] as String?,
    );
  }
}
