import '../models/vehicle.dart';

/// Contrato abstrato para persistência dos dados do veículo.
abstract class VehicleRepository {
  Future<Vehicle?> getVehicle();
  Future<void> saveVehicle(Vehicle vehicle);
}
