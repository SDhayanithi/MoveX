import 'driver_model.dart';
import 'vehicle_model.dart';

enum OrderStatus { active, upcoming, completed, cancelled }

class OrderModel {
  final String bookingId;
  final String serviceType; // e.g. house_shifting, bike_delivery, etc.
  final String pickupAddress;
  final String dropAddress;
  final String propertyType; // e.g. 1 BHK, Villa, Office
  final int labourCount;
  final String itemsSummary;
  final DateTime scheduleDate;
  final double totalPrice;
  final OrderStatus status;
  final String paymentMethod;
  final DriverModel? driver;
  final VehicleModel? vehicle;
  final DateTime createdAt;

  OrderModel({
    required this.bookingId,
    required this.serviceType,
    required this.pickupAddress,
    required this.dropAddress,
    required this.propertyType,
    required this.labourCount,
    required this.itemsSummary,
    required this.scheduleDate,
    required this.totalPrice,
    required this.status,
    required this.paymentMethod,
    this.driver,
    this.vehicle,
    required this.createdAt,
  });

  OrderModel copyWith({
    String? bookingId,
    String? serviceType,
    String? pickupAddress,
    String? dropAddress,
    String? propertyType,
    int? labourCount,
    String? itemsSummary,
    DateTime? scheduleDate,
    double? totalPrice,
    OrderStatus? status,
    String? paymentMethod,
    DriverModel? driver,
    VehicleModel? vehicle,
    DateTime? createdAt,
  }) {
    return OrderModel(
      bookingId: bookingId ?? this.bookingId,
      serviceType: serviceType ?? this.serviceType,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      dropAddress: dropAddress ?? this.dropAddress,
      propertyType: propertyType ?? this.propertyType,
      labourCount: labourCount ?? this.labourCount,
      itemsSummary: itemsSummary ?? this.itemsSummary,
      scheduleDate: scheduleDate ?? this.scheduleDate,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      driver: driver ?? this.driver,
      vehicle: vehicle ?? this.vehicle,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookingId': bookingId,
      'serviceType': serviceType,
      'pickupAddress': pickupAddress,
      'dropAddress': dropAddress,
      'propertyType': propertyType,
      'labourCount': labourCount,
      'itemsSummary': itemsSummary,
      'scheduleDate': scheduleDate.toIso8601String(),
      'totalPrice': totalPrice,
      'status': status.name,
      'paymentMethod': paymentMethod,
      'driver': driver?.toJson(),
      'vehicle': vehicle?.toJson(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      bookingId: json['bookingId'] ?? '',
      serviceType: json['serviceType'] ?? '',
      pickupAddress: json['pickupAddress'] ?? '',
      dropAddress: json['dropAddress'] ?? '',
      propertyType: json['propertyType'] ?? '1 BHK',
      labourCount: json['labourCount'] ?? 1,
      itemsSummary: json['itemsSummary'] ?? '',
      scheduleDate: DateTime.parse(json['scheduleDate'] ?? DateTime.now().toIso8601String()),
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
      status: OrderStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => OrderStatus.completed,
      ),
      paymentMethod: json['paymentMethod'] ?? 'UPI',
      driver: json['driver'] != null ? DriverModel.fromJson(json['driver']) : null,
      vehicle: json['vehicle'] != null ? VehicleModel.fromJson(json['vehicle']) : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}
