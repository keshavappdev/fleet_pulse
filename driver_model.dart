import '../../domain/entities/driver.dart';

class DriverModel extends Driver {
  const DriverModel({
    required super.id,
    required super.name,
    required super.phone,
    required super.email,
    required super.licenseNumber,
    required super.licenseExpiry,
    required super.status,
    super.assignedVehicleId,
    super.assignedVehiclePlate,
    required super.rating,
    required super.totalTrips,
    required super.totalDistanceKm,
    required super.joinedDate,
    required super.avatarInitials,
    required super.safetyScore,
  });
}