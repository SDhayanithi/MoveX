class VehicleModel {
  final String id;
  final String name;
  final String type;
  final String capacity;
  final String dimensions;
  final double basePrice;
  final double pricePerKm;
  final String iconUrl;
  final String description;

  VehicleModel({
    required this.id,
    required this.name,
    required this.type,
    required this.capacity,
    required this.dimensions,
    required this.basePrice,
    required this.pricePerKm,
    required this.iconUrl,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'capacity': capacity,
      'dimensions': dimensions,
      'basePrice': basePrice,
      'pricePerKm': pricePerKm,
      'iconUrl': iconUrl,
      'description': description,
    };
  }

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      capacity: json['capacity'] ?? '',
      dimensions: json['dimensions'] ?? '',
      basePrice: (json['basePrice'] as num?)?.toDouble() ?? 0.0,
      pricePerKm: (json['pricePerKm'] as num?)?.toDouble() ?? 0.0,
      iconUrl: json['iconUrl'] ?? '',
      description: json['description'] ?? '',
    );
  }
}
