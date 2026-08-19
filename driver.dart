import 'package:equatable/equatable.dart';

enum DriverStatus { onDuty, offDuty, onLeave, suspended }

extension DriverStatusX on DriverStatus {
  String get label {
    switch (this) {
      case DriverStatus.onDuty:
        return 'On Duty';
      case DriverStatus.offDuty:
        return 'Off Duty';
      case DriverStatus.onLeave:
        return 'On Leave';
      case DriverStatus.suspended:
        return 'Suspended';
    }
  }
}

class Driver extends Equatable {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String licenseNumber;
  final DateTime licenseExpiry;
  final DriverStatus status;
  final String? assignedVehicleId;
  final String? assignedVehiclePlate;
  final double rating; // 0-5
  final int totalTrips;
  final double totalDistanceKm;
  final DateTime joinedDate;
  final String avatarInitials;
  final double safetyScore; // 0-100

  const Driver({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.licenseNumber,
    required this.licenseExpiry,
    required this.status,
    this.assignedVehicleId,
    this.assignedVehiclePlate,
    required this.rating,
    required this.totalTrips,
    required this.totalDistanceKm,
    required this.joinedDate,
    required this.avatarInitials,
    required this.safetyScore,
  });

  bool get isLicenseExpiringSoon =>
      licenseExpiry.difference(DateTime.now()).inDays <= 30;

  @override
  List<Object?> get props => [
    id,
    name,
    phone,
    email,
    licenseNumber,
    licenseExpiry,
    status,
    assignedVehicleId,
    assignedVehiclePlate,
    rating,
    totalTrips,
    totalDistanceKm,
    joinedDate,
    avatarInitials,
    safetyScore,
  ];
}