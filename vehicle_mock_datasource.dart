import 'dart:math';
import '../../domain/entities/vehicle.dart';
import '../models/vehicle_model.dart';

/// Provides realistic in-memory mock vehicle data.
/// No network / no persistence — pure local simulation.
class VehicleMockDataSource {
  static final List<VehicleModel> _vehicles = _generateVehicles();

  Future<List<VehicleModel>> fetchVehicles() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return _vehicles;
  }

  Future<VehicleModel> fetchVehicleById(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _vehicles.firstWhere((v) => v.id == id);
  }

  static List<VehicleModel> _generateVehicles() {
    final rnd = Random(42);

    final data = <Map<String, dynamic>>[
      {'plate': 'FL-1042', 'make': 'Volvo', 'model': 'FH16', 'type': 'Truck', 'year': 2022, 'driver': 'Marcus Reid'},
      {'plate': 'FL-2091', 'make': 'Ford', 'model': 'Transit', 'type': 'Van', 'year': 2021, 'driver': 'Elena Cruz'},
      {'plate': 'FL-3157', 'make': 'Mercedes', 'model': 'Actros', 'type': 'Truck', 'year': 2023, 'driver': 'Sam O\'Neil'},
      {'plate': 'FL-4488', 'make': 'Toyota', 'model': 'Hilux', 'type': 'Pickup', 'year': 2020, 'driver': 'Priya Nair'},
      {'plate': 'FL-5309', 'make': 'Ford', 'model': 'F-150', 'type': 'Pickup', 'year': 2022, 'driver': null},
      {'plate': 'FL-6720', 'make': 'Isuzu', 'model': 'NPR', 'type': 'Truck', 'year': 2019, 'driver': 'David Kim'},
      {'plate': 'FL-7213', 'make': 'Toyota', 'model': 'HiAce', 'type': 'Van', 'year': 2021, 'driver': 'Grace Lin'},
      {'plate': 'FL-8845', 'make': 'Chevrolet', 'model': 'Silverado', 'type': 'Pickup', 'year': 2023, 'driver': 'Marcus Reid'},
      {'plate': 'FL-9012', 'make': 'MAN', 'model': 'TGX', 'type': 'Truck', 'year': 2020, 'driver': null},
      {'plate': 'FL-1187', 'make': 'Renault', 'model': 'Master', 'type': 'Van', 'year': 2022, 'driver': 'Ahmed Farouk'},
      {'plate': 'FL-2299', 'make': 'Nissan', 'model': 'Navara', 'type': 'Pickup', 'year': 2021, 'driver': 'Elena Cruz'},
      {'plate': 'FL-3364', 'make': 'Scania', 'model': 'R450', 'type': 'Truck', 'year': 2023, 'driver': 'Sam O\'Neil'},
      {'plate': 'FL-4470', 'make': 'Hyundai', 'model': 'Porter', 'type': 'Van', 'year': 2019, 'driver': null},
      {'plate': 'FL-5581', 'make': 'Mitsubishi', 'model': 'Fuso', 'type': 'Truck', 'year': 2022, 'driver': 'David Kim'},
      {'plate': 'FL-6602', 'make': 'Ford', 'model': 'Transit Custom', 'type': 'Van', 'year': 2023, 'driver': 'Grace Lin'},
      {'plate': 'FL-7743', 'make': 'Toyota', 'model': 'Land Cruiser', 'type': 'SUV', 'year': 2021, 'driver': 'Priya Nair'},
    ];

    final statuses = VehicleStatus.values;
    final now = DateTime.now();

    // Base coordinates around a metro region for believable clustering
    const baseLat = 28.6139;
    const baseLng = 77.2090;

    return List.generate(data.length, (i) {
      final d = data[i];
      final status = d['driver'] == null
          ? (rnd.nextBool() ? VehicleStatus.maintenance : VehicleStatus.offline)
          : statuses[rnd.nextInt(3)]; // active/idle/maintenance bias for assigned

      final lat = baseLat + (rnd.nextDouble() - 0.5) * 0.35;
      final lng = baseLng + (rnd.nextDouble() - 0.5) * 0.35;

      final route = List.generate(6, (j) {
        return VehicleLocation(
          lat: lat + (rnd.nextDouble() - 0.5) * 0.05 * (j + 1) / 6,
          lng: lng + (rnd.nextDouble() - 0.5) * 0.05 * (j + 1) / 6,
          address: 'Route waypoint ${j + 1}',
        );
      });

      return VehicleModel(
        id: 'veh_${i + 1}',
        plateNumber: d['plate'] as String,
        model: d['model'] as String,
        make: d['make'] as String,
        year: d['year'] as int,
        type: d['type'] as String,
        status: status,
        fuelLevel: (20 + rnd.nextInt(80)).toDouble(),
        mileage: (15000 + rnd.nextInt(120000)).toDouble(),
        assignedDriverId: d['driver'] != null ? 'drv_${(i % 8) + 1}' : null,
        assignedDriverName: d['driver'] as String?,
        lastServiceDate: now.subtract(Duration(days: 20 + rnd.nextInt(150))),
        nextServiceDate: now.add(Duration(days: rnd.nextInt(45) - 5)),
        currentLocation: VehicleLocation(
          lat: lat,
          lng: lng,
          address: _mockAddress(rnd),
        ),
        routeHistory: route,
        odometerHealth: (55 + rnd.nextInt(45)).toDouble(),
        imageAsset: d['type'] as String,
      );
    });
  }

  static String _mockAddress(Random rnd) {
    const streets = [
      'Sector 18 Industrial Area',
      'NH-8 Logistics Hub',
      'Ring Road Depot',
      'Cyber City Junction',
      'Old Airport Freight Yard',
      'Central Warehouse District',
      'MG Road Checkpoint',
      'Outer Ring Distribution Center',
    ];
    return streets[rnd.nextInt(streets.length)];
  }
}