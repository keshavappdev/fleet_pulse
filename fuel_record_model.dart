import '../../domain/entities/fuel_record.dart';

class FuelRecordModel extends FuelRecord {
  const FuelRecordModel({
    required super.id,
    required super.vehicleId,
    required super.vehiclePlate,
    required super.date,
    required super.liters,
    required super.costPerLiter,
    required super.totalCost,
    required super.odometerReading,
    required super.fuelType,
    required super.stationName,
    required super.isFullTank,
  });
}