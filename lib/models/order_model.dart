class OrderItemModel {
  final int? id;
  final String itemName;
  final int quantity;
  final double price;
  final String? color;

  OrderItemModel({
    this.id,
    required this.itemName,
    required this.quantity,
    required this.price,
    this.color,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'],
      itemName: json['itemName'],
      quantity: json['quantity'],
      price: double.parse(json['price'].toString()),
      color: json['color'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'itemName': itemName,
      'quantity': quantity,
      'price': price,
      if (color != null) 'color': color,
    };
  }
}

class OrderModel {
  final int id;
  final String orderNumber;
  final String dressType;
  final String status;
  final double totalPrice;
  final double advance;
  final DateTime? deliveryDate;
  final String? customerName;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.dressType,
    required this.status,
    required this.totalPrice,
    required this.advance,
    this.deliveryDate,
    this.customerName,
    this.items = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      orderNumber: json['orderNumber'],
      dressType: json['dressType'] ?? 'Unknown',
      status: json['status'],
      totalPrice: double.parse(json['totalPrice'].toString()),
      advance: double.parse(json['advance'].toString()),
      deliveryDate: json['deliveryDate'] != null
          ? DateTime.parse(json['deliveryDate'])
          : null,
      customerName: json['customer'] != null ? json['customer']['name'] : null,
      items: json['orderItems'] != null
          ? (json['orderItems'] as List)
              .map((i) => OrderItemModel.fromJson(i))
              .toList()
          : [],
    );
  }
}
