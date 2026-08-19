import '../domain/entities/vehicle.dart';

abstract class VehicleRepository {
  Future<List<Vehicle>> getVehicles();
  Future<Vehicle> getVehicleById(String id);
  Future<List<Vehicle>> searchVehicles(String query);
}