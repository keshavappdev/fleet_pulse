import 'package:equatable/equatable.dart';

enum FuelType { diesel, petrol, cng, electric }

extension FuelTypeX on FuelType {
  String get label {
    switch (this) {
      case FuelType.diesel:
        return 'Diesel';
      case FuelType.petrol:
        return 'Petrol';
      case FuelType.cng:
        return 'CNG';
      case FuelType.electric:
        return 'Electric';
    }
  }
}

class FuelRecord extends Equatable {
  final String id;
  final String vehicleId;
  final String vehiclePlate;
  final DateTime date;
  final double liters;
  final double costPerLiter;
  final double totalCost;
  final double odometerReading;
  final FuelType fuelType;
  final String stationName;
  final bool isFullTank;

  const FuelRecord({
    required this.id,
    required this.vehicleId,
    required this.vehiclePlate,
    required this.date,
    required this.liters,
    required this.costPerLiter,
    required this.totalCost,
    required this.odometerReading,
    required this.fuelType,
    required this.stationName,
    required this.isFullTank,
  });

  @override
  List<Object?> get props => [
    id,
    vehicleId,
    vehiclePlate,
    date,
    liters,
    costPerLiter,
    totalCost,
    odometerReading,
    fuelType,
    stationName,
    isFullTank,
  ];
}