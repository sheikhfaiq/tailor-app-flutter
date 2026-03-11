class CustomerModel {
  final int id;
  final String name;
  final String phone;
  final String? address;
  final String? notes;
  final DateTime? createdAt;
  final List<Map<String, dynamic>>? measurements;

  CustomerModel({
    required this.id,
    required this.name,
    required this.phone,
    this.address,
    this.notes,
    this.createdAt,
    this.measurements,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      address: json['address'],
      notes: json['notes'],
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'address': address,
      'notes': notes,
      if (measurements != null) 'measurements': measurements,
    };
  }
}
