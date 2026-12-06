import 'package:hive/hive.dart';
import '../models/vehicle.dart';
import 'vehicle_repository.dart';

/// Implementação offline do cadastro de veículo utilizando Hive.
class HiveVehicleRepository implements VehicleRepository {
  static const String _vehicleKey = 'current_vehicle';
  final Box<Map> _box;

  HiveVehicleRepository(this._box);

  @override
  Future<Vehicle?> getVehicle() async {
    final raw = _box.get(_vehicleKey);
    if (raw == null) return null;
    return Vehicle.fromMap(Map<String, dynamic>.from(raw));
  }

  @override
  Future<void> saveVehicle(Vehicle vehicle) async {
    await _box.put(_vehicleKey, vehicle.toMap());
  }
}
