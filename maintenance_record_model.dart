import '../../domain/entities/maintenance_record.dart';

class MaintenanceRecordModel extends MaintenanceRecord {
  const MaintenanceRecordModel({
    required super.id,
    required super.vehicleId,
    required super.vehiclePlate,
    required super.title,
    required super.type,
    required super.status,
    required super.date,
    required super.cost,
    required super.workshopName,
    required super.notes,
  });
}