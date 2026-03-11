class PaymentModel {
  final int id;
  final int orderId;
  final double amount;
  final String method;
  final DateTime date;

  PaymentModel({
    required this.id,
    required this.orderId,
    required this.amount,
    required this.method,
    required this.date,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'],
      orderId: json['orderId'],
      amount: double.parse(json['amount'].toString()),
      method: json['method'],
      date: DateTime.parse(json['date']),
    );
  }
}
