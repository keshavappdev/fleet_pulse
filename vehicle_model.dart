import '../../domain/entities/vehicle.dart';

class VehicleModel extends Vehicle {
  const VehicleModel({
    required super.id,
    required super.plateNumber,
    required super.model,
    required super.make,
    required super.year,
    required super.type,
    required super.status,
    required super.fuelLevel,
    required super.mileage,
    super.assignedDriverId,
    super.assignedDriverName,
    required super.lastServiceDate,
    required super.nextServiceDate,
    required super.currentLocation,
    required super.routeHistory,
    required super.odometerHealth,
    required super.imageAsset,
  });
}