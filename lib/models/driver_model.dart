class DriverModel {
  final String id;
  final String name;
  final String phone;
  final String avatarUrl;
  final String rating;
  final String vehicleNumber;
  final String vehicleType;
  final double latitude;
  final double longitude;

  DriverModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.avatarUrl,
    required this.rating,
    required this.vehicleNumber,
    required this.vehicleType,
    required this.latitude,
    required this.longitude,
  });

  DriverModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? avatarUrl,
    String? rating,
    String? vehicleNumber,
    String? vehicleType,
    double? latitude,
    double? longitude,
  }) {
    return DriverModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      rating: rating ?? this.rating,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'avatarUrl': avatarUrl,
      'rating': rating,
      'vehicleNumber': vehicleNumber,
      'vehicleType': vehicleType,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      avatarUrl: json['avatarUrl'] ?? '',
      rating: json['rating'] ?? '4.8',
      vehicleNumber: json['vehicleNumber'] ?? '',
      vehicleType: json['vehicleType'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
