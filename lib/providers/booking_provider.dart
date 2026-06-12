import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/vehicle_model.dart';

class BookingState {
  final String pickupAddress;
  final String dropAddress;
  final String propertyType; // 1 BHK, 2 BHK, 3 BHK, Villa, Office
  final List<String> selectedItems;
  final VehicleModel? selectedVehicle;
  final int labourCount;
  final DateTime? scheduleDateTime;
  final double estimatedDistanceKm;
  final double estimatedPrice;

  BookingState({
    this.pickupAddress = '',
    this.dropAddress = '',
    this.propertyType = '1 BHK',
    this.selectedItems = const [],
    this.selectedVehicle,
    this.labourCount = 1,
    this.scheduleDateTime,
    this.estimatedDistanceKm = 15.5,
    this.estimatedPrice = 0.0,
  });

  BookingState copyWith({
    String? pickupAddress,
    String? dropAddress,
    String? propertyType,
    List<String>? selectedItems,
    VehicleModel? selectedVehicle,
    int? labourCount,
    DateTime? scheduleDateTime,
    double? estimatedDistanceKm,
    double? estimatedPrice,
  }) {
    return BookingState(
      pickupAddress: pickupAddress ?? this.pickupAddress,
      dropAddress: dropAddress ?? this.dropAddress,
      propertyType: propertyType ?? this.propertyType,
      selectedItems: selectedItems ?? this.selectedItems,
      selectedVehicle: selectedVehicle ?? this.selectedVehicle,
      labourCount: labourCount ?? this.labourCount,
      scheduleDateTime: scheduleDateTime ?? this.scheduleDateTime,
      estimatedDistanceKm: estimatedDistanceKm ?? this.estimatedDistanceKm,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
    );
  }
}

class BookingNotifier extends StateNotifier<BookingState> {
  BookingNotifier() : super(BookingState());

  void setPickup(String address) {
    state = state.copyWith(pickupAddress: address);
    _calculatePrice();
  }

  void setDrop(String address) {
    state = state.copyWith(dropAddress: address);
    _calculatePrice();
  }

  void setPropertyType(String type) {
    state = state.copyWith(propertyType: type);
    _calculatePrice();
  }

  void toggleItem(String item) {
    final list = List<String>.from(state.selectedItems);
    if (list.contains(item)) {
      list.remove(item);
    } else {
      list.add(item);
    }
    state = state.copyWith(selectedItems: list);
    _calculatePrice();
  }

  void selectVehicle(VehicleModel vehicle) {
    state = state.copyWith(selectedVehicle: vehicle);
    _calculatePrice();
  }

  void setLabourCount(int count) {
    state = state.copyWith(labourCount: count);
    _calculatePrice();
  }

  void setSchedule(DateTime dt) {
    state = state.copyWith(scheduleDateTime: dt);
  }

  void reset() {
    state = BookingState();
  }

  void _calculatePrice() {
    double base = 10.0;
    if (state.selectedVehicle != null) {
      base = state.selectedVehicle!.basePrice + (state.selectedVehicle!.pricePerKm * state.estimatedDistanceKm);
    }
    
    // Add property premium
    if (state.propertyType == '2 BHK') base += 25.0;
    if (state.propertyType == '3 BHK') base += 50.0;
    if (state.propertyType == 'Villa') base += 90.0;
    if (state.propertyType == 'Office') base += 120.0;

    // Add items premium
    base += state.selectedItems.length * 4.50;

    // Add labour cost
    base += state.labourCount * 20.00;

    state = state.copyWith(estimatedPrice: double.parse(base.toStringAsFixed(2)));
  }
}

final bookingProvider = StateNotifierProvider<BookingNotifier, BookingState>((ref) {
  return BookingNotifier();
});
