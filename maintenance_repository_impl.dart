import '../domain/entities/maintenance_record.dart';
import '../domain/maintenance_repository.dart';
import 'datasources/maintenance_mock_datasource.dart';

class MaintenanceRepositoryImpl implements MaintenanceRepository {
  final MaintenanceMockDataSource dataSource;
  MaintenanceRepositoryImpl(this.dataSource);

  @override
  Future<List<MaintenanceRecord>> getMaintenanceRecords() => dataSource.fetchAll();

  @override
  Future<List<MaintenanceRecord>> getRecordsForVehicle(String vehicleId) =>
      dataSource.fetchForVehicle(vehicleId);
}