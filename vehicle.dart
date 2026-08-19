import 'package:equatable/equatable.dart';

enum VehicleStatus { active, idle, maintenance, offline }

extension VehicleStatusX on VehicleStatus {
  String get label {
    switch (this) {
      case VehicleStatus.active:
        return 'Active';
      case VehicleStatus.idle:
        return 'Idle';
      case VehicleStatus.maintenance:
        return 'Maintenance';
      case VehicleStatus.offline:
        return 'Offline';
    }
  }
}

class VehicleLocation extends Equatable {
  final double lat;
  final double lng;
  final String address;

  const VehicleLocation({
    required this.lat,
    required this.lng,
    required this.address,
  });

  @override
  List<Object?> get props => [lat, lng, address];
}

class Vehicle extends Equatable {
  final String id;
  final String plateNumber;
  final String model;
  final String make;
  final int year;
  final String type; // Truck, Van, Sedan, SUV
  final VehicleStatus status;
  final double fuelLevel; // 0-100
  final double mileage; // km
  final String? assignedDriverId;
  final String? assignedDriverName;
  final DateTime lastServiceDate;
  final DateTime nextServiceDate;
  final VehicleLocation currentLocation;
  final List<VehicleLocation> routeHistory;
  final double odometerHealth; // 0-100 engine health score
  final String imageAsset; // icon key used to render vehicle glyph

  const Vehicle({
    required this.id,
    required this.plateNumber,
    required this.model,
    required this.make,
    required this.year,
    required this.type,
    required this.status,
    required this.fuelLevel,
    required this.mileage,
    this.assignedDriverId,
    this.assignedDriverName,
    required this.lastServiceDate,
    required this.nextServiceDate,
    required this.currentLocation,
    required this.routeHistory,
    required this.odometerHealth,
    required this.imageAsset,
  });

  bool get isServiceDue =>
      nextServiceDate.difference(DateTime.now()).inDays <= 7;

  @override
  List<Object?> get props => [
    id,
    plateNumber,
    model,
    make,
    year,
    type,
    status,
    fuelLevel,
    mileage,
    assignedDriverId,
    assignedDriverName,
    lastServiceDate,
    nextServiceDate,
    currentLocation,
    routeHistory,
    odometerHealth,
    imageAsset,
  ];
}