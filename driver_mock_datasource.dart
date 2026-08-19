import 'dart:math';
import '../models/driver_model.dart';
import '../../domain/entities/driver.dart';

class DriverMockDataSource {
  static final List<DriverModel> _drivers = _generateDrivers();

  Future<List<DriverModel>> fetchDrivers() async {
    await Future.delayed(const Duration(milliseconds: 550));
    return _drivers;
  }

  Future<DriverModel> fetchDriverById(String id) async {
    await Future.delayed(const Duration(milliseconds: 350));
    return _drivers.firstWhere((d) => d.id == id);
  }

  static List<DriverModel> _generateDrivers() {
    final rnd = Random(11);
    final names = [
      'Marcus Reid',
      'Elena Cruz',
      'Sam O\'Neil',
      'Priya Nair',
      'David Kim',
      'Grace Lin',
      'Ahmed Farouk',
      'Nadia Popescu',
      'Tobias Ward',
      'Layla Haddad',
    ];
    final now = DateTime.now();
    final vehiclePlates = [
      'FL-1042',
      'FL-2091',
      'FL-3157',
      null,
      null,
      'FL-7213',
      'FL-1187',
      null,
      'FL-5581',
      'FL-6602',
    ];
    final statuses = DriverStatus.values;

    return List.generate(names.length, (i) {
      final name = names[i];
      final initials = name
          .split(' ')
          .map((n) => n.isNotEmpty ? n[0] : '')
          .take(2)
          .join()
          .toUpperCase();

      final status = vehiclePlates[i] == null
          ? statuses[1 + rnd.nextInt(3)]
          : DriverStatus.onDuty;

      return DriverModel(
        id: 'drv_${i + 1}',
        name: name,
        phone: '+1 555-01${(20 + i).toString().padLeft(2, '0')}',
        email: '${name.toLowerCase().replaceAll(RegExp(r"[^a-z]"), '.')}@fleetpulse.io',
        licenseNumber: 'DL-${9000 + rnd.nextInt(999)}',
        licenseExpiry: now.add(Duration(days: rnd.nextInt(400) - 15)),
        status: status,
        assignedVehicleId: vehiclePlates[i] != null ? 'veh_${i + 1}' : null,
        assignedVehiclePlate: vehiclePlates[i],
        rating: 3.5 + rnd.nextDouble() * 1.5,
        totalTrips: 40 + rnd.nextInt(400),
        totalDistanceKm: 2000 + rnd.nextInt(60000).toDouble(),
        joinedDate: now.subtract(Duration(days: 200 + rnd.nextInt(1200))),
        avatarInitials: initials,
        safetyScore: (60 + rnd.nextInt(40)).toDouble(),
      );
    });
  }
}