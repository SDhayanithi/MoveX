import '../../models/driver_model.dart';
import '../../models/order_model.dart';
import '../../models/vehicle_model.dart';

class OrderRepository {
  final List<OrderModel> _dummyOrders = [];

  OrderRepository() {
    _initDummyOrders();
  }

  void _initDummyOrders() {
    final now = DateTime.now();
    
    // Active Order
    _dummyOrders.add(OrderModel(
      bookingId: 'MX-9021',
      serviceType: 'House Shifting',
      pickupAddress: '742 Evergreen Terrace, Springfield',
      dropAddress: '123 Fake Street, Shelbyville',
      propertyType: '3 BHK',
      labourCount: 3,
      itemsSummary: 'Sofa, Dining Table, 12 Boxes, Refrigerator',
      scheduleDate: now.add(const Duration(hours: 2)),
      totalPrice: 129.99,
      status: OrderStatus.active,
      paymentMethod: 'Wallet',
      driver: DriverModel(
        id: 'dr_01',
        name: 'Marcus Vance',
        phone: '+1 (555) 789-0123',
        avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=200',
        rating: '4.9',
        vehicleNumber: 'NY-889B-GP',
        vehicleType: 'Mini Truck',
        latitude: 40.7128,
        longitude: -74.0060,
      ),
      vehicle: VehicleModel(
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
      createdAt: now.subtract(const Duration(hours: 1)),
    ));

    // Upcoming Order
    _dummyOrders.add(OrderModel(
      bookingId: 'MX-8711',
      serviceType: 'Office Shifting',
      pickupAddress: 'Financial District, Manhattan',
      dropAddress: 'Dumbo, Brooklyn',
      propertyType: 'Office (10 Desks)',
      labourCount: 5,
      itemsSummary: '10 Monitors, 10 Desks, Office Chairs, Server Rack',
      scheduleDate: now.add(const Duration(days: 2, hours: 4)),
      totalPrice: 450.00,
      status: OrderStatus.upcoming,
      paymentMethod: 'Business Credit',
      driver: null,
      vehicle: VehicleModel(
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
      createdAt: now.subtract(const Duration(days: 1)),
    ));

    // Completed Order
    _dummyOrders.add(OrderModel(
      bookingId: 'MX-4091',
      serviceType: 'Courier Shifting',
      pickupAddress: '88 Broadway, Brooklyn',
      dropAddress: '55 Wall St, Financial District',
      propertyType: 'Small Package',
      labourCount: 0,
      itemsSummary: 'Envelope Box (Confidential Papers)',
      scheduleDate: now.subtract(const Duration(days: 3)),
      totalPrice: 12.50,
      status: OrderStatus.completed,
      paymentMethod: 'UPI',
      driver: DriverModel(
        id: 'dr_03',
        name: 'Steve Rogers',
        phone: '+1 (555) 444-3322',
        avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=200',
        rating: '4.8',
        vehicleNumber: 'BK-552-CAP',
        vehicleType: 'Bike',
        latitude: 40.7061,
        longitude: -73.9969,
      ),
      vehicle: VehicleModel(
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
      createdAt: now.subtract(const Duration(days: 3, hours: 1)),
    ));

    // Cancelled Order
    _dummyOrders.add(OrderModel(
      bookingId: 'MX-2910',
      serviceType: 'Furniture Moving',
      pickupAddress: 'Chelsea Market, NY',
      dropAddress: 'SoHo Galleria, NY',
      propertyType: '1 BHK Size',
      labourCount: 2,
      itemsSummary: 'Vintage Wardrobe, Lounge Chair',
      scheduleDate: now.subtract(const Duration(days: 7)),
      totalPrice: 75.00,
      status: OrderStatus.cancelled,
      paymentMethod: 'Wallet',
      driver: null,
      vehicle: null,
      createdAt: now.subtract(const Duration(days: 7, hours: 3)),
    ));
  }

  Future<List<OrderModel>> getOrders() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return List.from(_dummyOrders);
  }

  Future<OrderModel> createOrder(OrderModel newOrder) async {
    await Future.delayed(const Duration(milliseconds: 1500));
    final savedOrder = newOrder.copyWith(
      bookingId: 'MX-${1000 + _dummyOrders.length + 1}',
      driver: DriverModel(
        id: 'dr_generated',
        name: 'Dominic Toretto',
        phone: '+1 (555) 909-1234',
        avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&q=80&w=200',
        rating: '5.0',
        vehicleNumber: 'LA-1970-DOM',
        vehicleType: 'Cargo Van',
        latitude: 40.7128,
        longitude: -74.0060,
      ),
    );
    _dummyOrders.insert(0, savedOrder);
    return savedOrder;
  }

  Future<void> cancelOrder(String bookingId) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final index = _dummyOrders.indexWhere((o) => o.bookingId == bookingId);
    if (index != -1) {
      _dummyOrders[index] = _dummyOrders[index].copyWith(status: OrderStatus.cancelled);
    }
  }
}
