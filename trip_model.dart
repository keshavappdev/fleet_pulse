import '../../domain/entities/trip.dart';

class TripModel extends Trip {
  const TripModel({
    required super.id,
    required super.vehicleId,
    required super.vehiclePlate,
    required super.driverId,
    required super.driverName,
    required super.originAddress,
    required super.destinationAddress,
    required super.startTime,
    super.endTime,
    required super.distanceKm,
    required super.status,
    required super.fuelUsedLiters,
    required super.avgSpeedKmh,
  });
}