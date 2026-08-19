import 'entities/fuel_record.dart';

abstract class FuelRepository {
  Future<List<FuelRecord>> getFuelRecords();
  Future<List<FuelRecord>> getFuelRecordsForVehicle(String vehicleId);
}