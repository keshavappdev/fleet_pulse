import 'dart:math';
import '../models/maintenance_record_model.dart';
import '../../domain/entities/maintenance_record.dart';

class MaintenanceMockDataSource {
  static final List<MaintenanceRecordModel> _records = _generate();

  Future<List<MaintenanceRecordModel>> fetchAll() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _records;
  }

  Future<List<MaintenanceRecordModel>> fetchForVehicle(String vehicleId) async {
    await Future.delayed(const Duration(milliseconds: 350));
    return _records.where((r) => r.vehicleId == vehicleId).toList();
  }

  static List<MaintenanceRecordModel> _generate() {
    final rnd = Random(53);
    final now = DateTime.now();
    final vehicles = [
      ('veh_1', 'FL-1042'),
      ('veh_2', 'FL-2091'),
      ('veh_3', 'FL-3157'),
      ('veh_5', 'FL-5309'),
      ('veh_6', 'FL-6720'),
      ('veh_9', 'FL-9012'),
      ('veh_13', 'FL-4470'),
      ('veh_14', 'FL-5581'),
    ];
    final tasks = [
      'Oil Change & Filter Replacement',
      'Brake Pad Replacement',
      'Tire Rotation & Balancing',
      'Transmission Service',
      'Battery Replacement',
      'Air Filter Replacement',
      'Coolant System Flush',
      'Suspension Inspection',
      'Annual Safety Inspection',
      'Engine Diagnostic Check',
    ];
    final workshops = [
      'FleetCare Central Garage',
      'AutoPro Service Center',
      'Metro Truck Workshop',
      'QuickFix Fleet Services',
    ];

    final statuses = MaintenanceStatus.values;
    final types = MaintenanceType.values;

    return List.generate(35, (i) {
      final v = vehicles[rnd.nextInt(vehicles.length)];
      final status = statuses[rnd.nextInt(statuses.length)];
      final isFuture = status == MaintenanceStatus.upcoming;
      final date = isFuture
          ? now.add(Duration(days: rnd.nextInt(30) + 1))
          : now.subtract(Duration(days: rnd.nextInt(120)));

      return MaintenanceRecordModel(
        id: 'maint_${i + 1}',
        vehicleId: v.$1,
        vehiclePlate: v.$2,
        title: tasks[rnd.nextInt(tasks.length)],
        type: types[rnd.nextInt(types.length)],
        status: status,
        date: date,
        cost: double.parse((30 + rnd.nextInt(450)).toStringAsFixed(2)),
        workshopName: workshops[rnd.nextInt(workshops.length)],
        notes: 'Routine check performed per fleet maintenance schedule.',
      );
    })
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}