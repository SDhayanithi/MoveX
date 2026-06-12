import 'package:dio/dio.dart';
import '../config/app_config.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(milliseconds: AppConfig.apiTimeoutMs),
    receiveTimeout: const Duration(milliseconds: AppConfig.apiTimeoutMs),
  ));

  // Simulates a GET request with delay
  Future<Map<String, dynamic>> get(String endpoint, {Map<String, dynamic>? queryParameters}) async {
    if (AppConfig.isMockMode) {
      await Future.delayed(AppConfig.simulatedDelay);
      return _getMockResponse(endpoint, queryParams: queryParameters);
    } else {
      final response = await _dio.get(endpoint, queryParameters: queryParameters);
      return response.data;
    }
  }

  // Simulates a POST request with delay
  Future<Map<String, dynamic>> post(String endpoint, {dynamic data}) async {
    if (AppConfig.isMockMode) {
      await Future.delayed(AppConfig.simulatedDelay);
      return _getMockResponse(endpoint, data: data);
    } else {
      final response = await _dio.post(endpoint, data: data);
      return response.data;
    }
  }

  // Local Mock Database
  Map<String, dynamic> _getMockResponse(String endpoint, {Map<String, dynamic>? queryParams, dynamic data}) {
    if (endpoint.contains('/vehicles')) {
      return {
        'status': 'success',
        'data': [
          {
            'id': 'v_bike',
            'name': 'Bike Delivery',
            'type': 'Bike',
            'capacity': 'Up to 20 Kg',
            'dimensions': '40 x 40 x 40 cm',
            'basePrice': 4.99,
            'pricePerKm': 0.50,
            'iconUrl': 'https://images.unsplash.com/photo-1485965120184-e220f721d03e?auto=format&fit=crop&q=80&w=200',
            'description': 'Ideal for books, documents, keys, food, and small packages.'
          },
          {
            'id': 'v_mini_truck',
            'name': 'Mini Truck (Tata Ace)',
            'type': 'Mini Truck',
            'capacity': 'Up to 850 Kg',
            'dimensions': '7 x 4 x 5 ft',
            'basePrice': 19.99,
            'pricePerKm': 1.20,
            'iconUrl': 'https://images.unsplash.com/photo-1601584115197-04ecc0da31d7?auto=format&fit=crop&q=80&w=200',
            'description': 'Perfect for standard 1 BHK shifts, appliances, and retail items.'
          },
          {
            'id': 'v_large_truck',
            'name': 'Heavy Duty Cargo Truck',
            'type': 'Truck',
            'capacity': 'Up to 3.5 Tons',
            'dimensions': '14 x 6 x 7 ft',
            'basePrice': 49.99,
            'pricePerKm': 2.50,
            'iconUrl': 'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&q=80&w=200',
            'description': 'Designed for multi-room relocation, business goods, and warehouse shipments.'
          },
          {
            'id': 'v_warehousing',
            'name': 'Safe Vault (Container)',
            'type': 'Warehouse Transport',
            'capacity': 'Up to 10 Tons',
            'dimensions': '20 x 8 x 8 ft',
            'basePrice': 99.99,
            'pricePerKm': 4.00,
            'iconUrl': 'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&q=80&w=200',
            'description': 'Premium large cargo containment with absolute weatherproofing.'
          }
        ]
      };
    } else if (endpoint.contains('/payments/wallet')) {
      return {
        'status': 'success',
        'balance': 250.00,
        'transactions': [
          {
            'id': 'tx_101',
            'amount': '45.00',
            'isCredit': false,
            'description': 'Paid for Shifting Order #3021',
            'timestamp': DateTime.now().subtract(const Duration(days: 2)).toIso8601String()
          },
          {
            'id': 'tx_102',
            'amount': '150.00',
            'isCredit': true,
            'description': 'Added via UPI Gateway',
            'timestamp': DateTime.now().subtract(const Duration(days: 4)).toIso8601String()
          },
          {
            'id': 'tx_103',
            'amount': '145.00',
            'isCredit': true,
            'description': 'Refund for cancelled Order #2910',
            'timestamp': DateTime.now().subtract(const Duration(days: 7)).toIso8601String()
          }
        ]
      };
    } else if (endpoint.contains('/notifications')) {
      return {
        'status': 'success',
        'data': [
          {
            'id': 'nt_1',
            'title': 'Driver Assigned!',
            'body': 'John Doe (Tata Ace) is on his way to your pickup address.',
            'type': 'orders',
            'timestamp': DateTime.now().subtract(const Duration(minutes: 15)).toIso8601String(),
            'isRead': false
          },
          {
            'id': 'nt_2',
            'title': '20% Off Coupon Applied',
            'body': 'Your promo code MOVEX20 was applied successfully.',
            'type': 'promotions',
            'timestamp': DateTime.now().subtract(const Duration(hours: 3)).toIso8601String(),
            'isRead': true
          },
          {
            'id': 'nt_3',
            'title': 'Wallet Balance Low',
            'body': 'Your current wallet balance is \$25.00. Recharge soon to book riders hassle-free.',
            'type': 'payments',
            'timestamp': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
            'isRead': true
          }
        ]
      };
    }
    
    return {'status': 'success', 'message': 'Endpoint processed successfully'};
  }
}
