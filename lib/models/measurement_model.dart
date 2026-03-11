class MeasurementTypeModel {
  final int id;
  final String nameEn;
  final String nameUr;
  final String unit;

  MeasurementTypeModel({
    required this.id,
    required this.nameEn,
    required this.nameUr,
    required this.unit,
  });

  factory MeasurementTypeModel.fromJson(Map<String, dynamic> json) {
    return MeasurementTypeModel(
      id: json['id'],
      nameEn: json['nameEn'],
      nameUr: json['nameUr'],
      unit: json['unit'],
    );
  }
}

class CustomerMeasurementModel {
  final int id;
  final int customerId;
  final int measurementTypeId;
  final String value;
  final MeasurementTypeModel? type;

  CustomerMeasurementModel({
    required this.id,
    required this.customerId,
    required this.measurementTypeId,
    required this.value,
    this.type,
  });

  factory CustomerMeasurementModel.fromJson(Map<String, dynamic> json) {
    return CustomerMeasurementModel(
      id: json['id'],
      customerId: json['customerId'],
      measurementTypeId: json['measurementTypeId'],
      value: json['value'],
      type: json['type'] != null
          ? MeasurementTypeModel.fromJson(json['type'])
          : null,
    );
  }
}
