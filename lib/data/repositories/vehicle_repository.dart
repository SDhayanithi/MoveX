import '../../models/vehicle_model.dart';

class VehicleRepository {
  final List<VehicleModel> _vehicles = [
    VehicleModel(
      id: 'v_bike',
      name: 'Bike Delivery',
      type: 'Bike',
      capacity: 'Up to 20 Kg',
      dimensions: '40 x 40 x 40 cm',
      basePrice: 4.99,
      pricePerKm: 0.50,
      iconUrl: 'https://images.unsplash.com/photo-1485965120184-e220f721d03e?auto=format&fit=crop&q=80&w=200',
      description: 'Ideal for books, documents, keys, food, and small packages.'
    ),
    VehicleModel(
      id: 'v_mini_truck',
      name: 'Mini Truck (Tata Ace)',
      type: 'Mini Truck',
      capacity: 'Up to 850 Kg',
      dimensions: '7 x 4 x 5 ft',
      basePrice: 19.99,
      pricePerKm: 1.20,
      iconUrl: 'https://images.unsplash.com/photo-1601584115197-04ecc0da31d7?auto=format&fit=crop&q=80&w=200',
      description: 'Perfect for standard 1 BHK shifts, appliances, and retail items.'
    ),
    VehicleModel(
      id: 'v_large_truck',
      name: 'Heavy Duty Cargo Truck',
      type: 'Truck',
      capacity: 'Up to 3.5 Tons',
      dimensions: '14 x 6 x 7 ft',
      basePrice: 49.99,
      pricePerKm: 2.50,
      iconUrl: 'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&q=80&w=200',
      description: 'Designed for multi-room relocation, business goods, and warehouse shipments.'
    ),
    VehicleModel(
      id: 'v_warehousing',
      name: 'Safe Vault (Container)',
      type: 'Warehouse Transport',
      capacity: 'Up to 10 Tons',
      dimensions: '20 x 8 x 8 ft',
      basePrice: 99.99,
      pricePerKm: 4.00,
      iconUrl: 'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&q=80&w=200',
      description: 'Premium large cargo containment with absolute weatherproofing.'
    )
  ];

  Future<List<VehicleModel>> getVehicles() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List.from(_vehicles);
  }
}
