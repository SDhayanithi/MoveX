import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/vehicle_model.dart';
import '../../data/repositories/vehicle_repository.dart';

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  return VehicleRepository();
});

final vehicleProvider = FutureProvider<List<VehicleModel>>((ref) async {
  final repo = ref.read(vehicleRepositoryProvider);
  return repo.getVehicles();
});
