import 'package:equatable/equatable.dart';

enum TripStatus { completed, inProgress, scheduled, cancelled }

extension TripStatusX on TripStatus {
  String get label {
    switch (this) {
      case TripStatus.completed:
        return 'Completed';
      case TripStatus.inProgress:
        return 'In Progress';
      case TripStatus.scheduled:
        return 'Scheduled';
      case TripStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class Trip extends Equatable {
  final String id;
  final String vehicleId;
  final String vehiclePlate;
  final String driverId;
  final String driverName;
  final String originAddress;
  final String destinationAddress;
  final DateTime startTime;
  final DateTime? endTime;
  final double distanceKm;
  final TripStatus status;
  final double fuelUsedLiters;
  final double avgSpeedKmh;

  const Trip({
    required this.id,
    required this.vehicleId,
    required this.vehiclePlate,
    required this.driverId,
    required this.driverName,
    required this.originAddress,
    required this.destinationAddress,
    required this.startTime,
    this.endTime,
    required this.distanceKm,
    required this.status,
    required this.fuelUsedLiters,
    required this.avgSpeedKmh,
  });

  Duration? get duration =>
      endTime != null ? endTime!.difference(startTime) : null;

  @override
  List<Object?> get props => [
    id,
    vehicleId,
    vehiclePlate,
    driverId,
    driverName,
    originAddress,
    destinationAddress,
    startTime,
    endTime,
    distanceKm,
    status,
    fuelUsedLiters,
    avgSpeedKmh,
  ];
}