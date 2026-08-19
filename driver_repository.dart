import 'entities/driver.dart';

abstract class DriverRepository {
  Future<List<Driver>> getDrivers();
  Future<Driver> getDriverById(String id);
}