import '../domain/entities/driver.dart';
import '../domain/driver_repository.dart';
import 'datasources/driver_mock_datasource.dart';

class DriverRepositoryImpl implements DriverRepository {
  final DriverMockDataSource dataSource;
  DriverRepositoryImpl(this.dataSource);

  @override
  Future<List<Driver>> getDrivers() => dataSource.fetchDrivers();

  @override
  Future<Driver> getDriverById(String id) => dataSource.fetchDriverById(id);
}