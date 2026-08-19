import 'entities/maintenance_record.dart';

abstract class MaintenanceRepository {
  Future<List<MaintenanceRecord>> getMaintenanceRecords();
  Future<List<MaintenanceRecord>> getRecordsForVehicle(String vehicleId);
}