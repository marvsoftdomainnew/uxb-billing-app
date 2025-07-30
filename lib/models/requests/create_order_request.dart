class CreateOrderRequest {
  final String customerName;
  final String customerMobile;
  final String sgst;
  final String cgst;
  final String serviceCharge;
  final String discount;
  final List<OrderItem> items;

  CreateOrderRequest({
    required this.customerName,
    required this.customerMobile,
    required this.sgst,
    required this.cgst,
    required this.serviceCharge,
    required this.discount,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      'customerName': customerName,
      'customerMobile': customerMobile,
      'sgst': sgst,
      'cgst': cgst,
      'serviceCharge': serviceCharge,
      'discount': discount,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

class OrderItem {
  final String productId;
  final int quantity;

  OrderItem({
    required this.productId,
    required this.quantity,
  });

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'quantity': quantity,
    };
  }
}
