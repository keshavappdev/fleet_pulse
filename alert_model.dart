import '../../domain/entities/alert.dart';

class AlertModel extends AppAlert {
  const AlertModel({
    required super.id,
    required super.title,
    required super.message,
    required super.severity,
    required super.category,
    required super.timestamp,
    required super.isRead,
    super.relatedVehiclePlate,
  });
}