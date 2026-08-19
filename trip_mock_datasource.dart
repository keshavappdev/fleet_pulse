import 'dart:math';
import '../models/trip_model.dart';
import '../../domain/entities/trip.dart';

class TripMockDataSource {
  static final List<TripModel> _trips = _generateTrips();

  Future<List<TripModel>> fetchTrips() async {
    await Future.delayed(const Duration(milliseconds: 550));
    return _trips;
  }

  Future<List<TripModel>> fetchTripsForVehicle(String vehicleId) async {
    await Future.delayed(const Duration(milliseconds: 350));
    return _trips.where((t) => t.vehicleId == vehicleId).toList();
  }

  static List<TripModel> _generateTrips() {
    final rnd = Random(23);
    final now = DateTime.now();

    final locations = [
      'Warehouse A, Sector 18',
      'Client Hub, MG Road',
      'Depot 3, Ring Road',
      'Sector 21 Logistics Park',
      'Airport Cargo Terminal',
      'Depot 1, Cyber City',
      'Central Distribution Center',
      'Outer Ring Freight Yard',
      'North Industrial Zone',
      'Retail Store #14',
    ];

    final drivers = [
      ('drv_1', 'Marcus Reid', 'veh_1', 'FL-1042'),
      ('drv_2', 'Elena Cruz', 'veh_2', 'FL-2091'),
      ('drv_3', 'Sam O\'Neil', 'veh_3', 'FL-3157'),
      ('drv_4', 'Priya Nair', 'veh_4', 'FL-4488'),
      ('drv_6', 'David Kim', 'veh_6', 'FL-6720'),
      ('drv_7', 'Grace Lin', 'veh_7', 'FL-7213'),
      ('drv_8', 'Marcus Reid', 'veh_8', 'FL-8845'),
      ('drv_10', 'Ahmed Farouk', 'veh_10', 'FL-1187'),
    ];

    final statuses = [
      TripStatus.completed,
      TripStatus.completed,
      TripStatus.completed,
      TripStatus.inProgress,
      TripStatus.scheduled,
      TripStatus.cancelled,
    ];

    return List.generate(40, (i) {
      final d = drivers[rnd.nextInt(drivers.length)];
      final status = statuses[rnd.nextInt(statuses.length)];
      final start = now.subtract(Duration(
        days: rnd.nextInt(21),
        hours: rnd.nextInt(23),
        minutes: rnd.nextInt(59),
      ));
      final distance = 5 + rnd.nextDouble() * 90;
      final durationMins = (distance / (30 + rnd.nextInt(40))) * 60;
      final end = status == TripStatus.completed || status == TripStatus.cancelled
          ? start.add(Duration(minutes: durationMins.toInt()))
          : null;

      String origin = locations[rnd.nextInt(locations.length)];
      String dest = locations[rnd.nextInt(locations.length)];
      while (dest == origin) {
        dest = locations[rnd.nextInt(locations.length)];
      }

      return TripModel(
        id: 'trip_${i + 1}',
        vehicleId: d.$3,
        vehiclePlate: d.$4,
        driverId: d.$1,
        driverName: d.$2,
        originAddress: origin,
        destinationAddress: dest,
        startTime: start,
        endTime: end,
        distanceKm: double.parse(distance.toStringAsFixed(1)),
        status: status,
        fuelUsedLiters: double.parse((distance * 0.12).toStringAsFixed(1)),
        avgSpeedKmh: (30 + rnd.nextInt(40)).toDouble(),
      );
    })
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
  }
}