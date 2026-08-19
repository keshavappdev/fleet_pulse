import '../domain/entities/vehicle.dart';
import '../domain/vehicle_repository.dart';
import 'datasources/vehicle_mock_datasource.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  final VehicleMockDataSource dataSource;

  VehicleRepositoryImpl(this.dataSource);

  @override
  Future<List<Vehicle>> getVehicles() async {
    return dataSource.fetchVehicles();
  }

  @override
  Future<Vehicle> getVehicleById(String id) async {
    return dataSource.fetchVehicleById(id);
  }

  @override
  Future<List<Vehicle>> searchVehicles(String query) async {
    final vehicles = await dataSource.fetchVehicles();
    final q = query.toLowerCase();
    return vehicles.where((v) {
      return v.plateNumber.toLowerCase().contains(q) ||
          v.model.toLowerCase().contains(q) ||
          v.make.toLowerCase().contains(q) ||
          (v.assignedDriverName?.toLowerCase().contains(q) ?? false);
    }).toList();
  }
}