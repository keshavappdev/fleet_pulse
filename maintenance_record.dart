import 'package:equatable/equatable.dart';

enum MaintenanceType { scheduled, repair, inspection, emergency }
enum MaintenanceStatus { completed, inProgress, upcoming, overdue }

extension MaintenanceTypeX on MaintenanceType {
  String get label {
    switch (this) {
      case MaintenanceType.scheduled:
        return 'Scheduled';
      case MaintenanceType.repair:
        return 'Repair';
      case MaintenanceType.inspection:
        return 'Inspection';
      case MaintenanceType.emergency:
        return 'Emergency';
    }
  }
}

extension MaintenanceStatusX on MaintenanceStatus {
  String get label {
    switch (this) {
      case MaintenanceStatus.completed:
        return 'Completed';
      case MaintenanceStatus.inProgress:
        return 'In Progress';
      case MaintenanceStatus.upcoming:
        return 'Upcoming';
      case MaintenanceStatus.overdue:
        return 'Overdue';
    }
  }
}

class MaintenanceRecord extends Equatable {
  final String id;
  final String vehicleId;
  final String vehiclePlate;
  final String title;
  final MaintenanceType type;
  final MaintenanceStatus status;
  final DateTime date;
  final double cost;
  final String workshopName;
  final String notes;

  const MaintenanceRecord({
    required this.id,
    required this.vehicleId,
    required this.vehiclePlate,
    required this.title,
    required this.type,
    required this.status,
    required this.date,
    required this.cost,
    required this.workshopName,
    required this.notes,
  });

  @override
  List<Object?> get props => [
    id,
    vehicleId,
    vehiclePlate,
    title,
    type,
    status,
    date,
    cost,
    workshopName,
    notes,
  ];
}