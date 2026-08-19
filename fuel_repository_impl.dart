import '../domain/entities/fuel_record.dart';
import '../domain/fuel_repository.dart';
import 'datasources/fuel_mock_datasource.dart';

class FuelRepositoryImpl implements FuelRepository {
  final FuelMockDataSource dataSource;
  FuelRepositoryImpl(this.dataSource);

  @override
  Future<List<FuelRecord>> getFuelRecords() => dataSource.fetchAll();

  @override
  Future<List<FuelRecord>> getFuelRecordsForVehicle(String vehicleId) =>
      dataSource.fetchForVehicle(vehicleId);
}