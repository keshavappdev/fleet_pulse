import 'package:equatable/equatable.dart';

enum AlertSeverity { critical, warning, info }
enum AlertCategory { maintenance, fuel, driver, vehicle, trip, system }

extension AlertSeverityX on AlertSeverity {
  String get label {
    switch (this) {
      case AlertSeverity.critical:
        return 'Critical';
      case AlertSeverity.warning:
        return 'Warning';
      case AlertSeverity.info:
        return 'Info';
    }
  }
}

extension AlertCategoryX on AlertCategory {
  String get label {
    switch (this) {
      case AlertCategory.maintenance:
        return 'Maintenance';
      case AlertCategory.fuel:
        return 'Fuel';
      case AlertCategory.driver:
        return 'Driver';
      case AlertCategory.vehicle:
        return 'Vehicle';
      case AlertCategory.trip:
        return 'Trip';
      case AlertCategory.system:
        return 'System';
    }
  }
}

class AppAlert extends Equatable {
  final String id;
  final String title;
  final String message;
  final AlertSeverity severity;
  final AlertCategory category;
  final DateTime timestamp;
  final bool isRead;
  final String? relatedVehiclePlate;

  const AppAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.severity,
    required this.category,
    required this.timestamp,
    required this.isRead,
    this.relatedVehiclePlate,
  });

  AppAlert copyWith({bool? isRead}) {
    return AppAlert(
      id: id,
      title: title,
      message: message,
      severity: severity,
      category: category,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
      relatedVehiclePlate: relatedVehiclePlate,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    message,
    severity,
    category,
    timestamp,
    isRead,
    relatedVehiclePlate,
  ];
}