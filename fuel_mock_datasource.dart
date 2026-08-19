import 'dart:math';
import '../models/fuel_record_model.dart';
import '../../domain/entities/fuel_record.dart';

class FuelMockDataSource {
  static final List<FuelRecordModel> _records = _generate();

  Future<List<FuelRecordModel>> fetchAll() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _records;
  }

  Future<List<FuelRecordModel>> fetchForVehicle(String vehicleId) async {
    await Future.delayed(const Duration(milliseconds: 350));
    return _records.where((r) => r.vehicleId == vehicleId).toList();
  }

  static List<FuelRecordModel> _generate() {
    final rnd = Random(31);
    final now = DateTime.now();
    final vehicles = [
      ('veh_1', 'FL-1042'),
      ('veh_2', 'FL-2091'),
      ('veh_3', 'FL-3157'),
      ('veh_4', 'FL-4488'),
      ('veh_6', 'FL-6720'),
      ('veh_7', 'FL-7213'),
      ('veh_8', 'FL-8845'),
      ('veh_10', 'FL-1187'),
    ];
    final stations = [
      'Shell Highway Station',
      'BP Fleet Depot',
      'IndianOil Express',
      'HP Metro Station',
      'Total Energy Point',
    ];

    return List.generate(50, (i) {
      final v = vehicles[rnd.nextInt(vehicles.length)];
      final liters = 25 + rnd.nextDouble() * 45;
      final pricePerLiter = 1.4 + rnd.nextDouble() * 0.5;
      return FuelRecordModel(
        id: 'fuel_${i + 1}',
        vehicleId: v.$1,
        vehiclePlate: v.$2,
        date: now.subtract(Duration(days: rnd.nextInt(60))),
        liters: double.parse(liters.toStringAsFixed(1)),
        costPerLiter: double.parse(pricePerLiter.toStringAsFixed(2)),
        totalCost: double.parse((liters * pricePerLiter).toStringAsFixed(2)),
        odometerReading: (20000 + rnd.nextInt(100000)).toDouble(),
        fuelType: FuelType.values[rnd.nextInt(2)], // mostly diesel/petrol
        stationName: stations[rnd.nextInt(stations.length)],
        isFullTank: rnd.nextBool(),
      );
    })
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}