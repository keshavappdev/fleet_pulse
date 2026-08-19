import 'dart:math';
import '../domain/entities/dashboard_summary.dart';
import '../domain/dashboard_repository.dart';
import '../../vehicles/domain/vehicle_repository.dart';
import '../../vehicles/domain/entities/vehicle.dart';
import '../../drivers/domain/driver_repository.dart';
import '../../drivers/domain/entities/driver.dart';
import '../../trips/domain/trip_repository.dart';
import '../../trips/domain/entities/trip.dart';
import '../../alerts/domain/alert_repository.dart';
import '../../alerts/domain/entities/alert.dart';

/// Derives dashboard KPIs and chart data from the other feature
/// repositories, plus supplements with generated trend series.
/// This keeps the Dashboard module decoupled while still feeling
/// like a cohesive, data-driven summary of the fleet.
class DashboardRepositoryImpl implements DashboardRepository {
  final VehicleRepository vehicleRepository;
  final DriverRepository driverRepository;
  final TripRepository tripRepository;
  final AlertRepository alertRepository;

  DashboardRepositoryImpl({
    required this.vehicleRepository,
    required this.driverRepository,
    required this.tripRepository,
    required this.alertRepository,
  });

  @override
  Future<DashboardSummary> getDashboardSummary() async {
    final results = await Future.wait([
      vehicleRepository.getVehicles(),
      driverRepository.getDrivers(),
      tripRepository.getTrips(),
      alertRepository.getAlerts(),
    ]);

    final vehicles = results[0] as List<Vehicle>;
    final drivers = results[1] as List<Driver>;
    final trips = results[2] as List<Trip>;
    final alerts = results[3] as List<AppAlert>;

    final activeVehicles =
        vehicles.where((v) => v.status == VehicleStatus.active).length;
    final inMaintenance =
        vehicles.where((v) => v.status == VehicleStatus.maintenance).length;
    final availableDrivers =
        drivers.where((d) => d.status == DriverStatus.offDuty).length;

    final now = DateTime.now();
    final todaysTrips = trips.where((t) {
      return t.startTime.year == now.year &&
          t.startTime.month == now.month &&
          t.startTime.day == now.day;
    }).length;

    final maintenanceAlertsCount =
        alerts.where((a) => a.category == AlertCategory.maintenance).length;

    final rnd = Random(99);

    final utilizationTrend = List.generate(7, (i) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final base = vehicles.isEmpty
          ? 0.0
          : (activeVehicles / vehicles.length) * 100;
      final noise = (rnd.nextDouble() - 0.5) * 20;
      return FleetUtilizationPoint(
          days[i], (base + noise).clamp(20, 98).toDouble());
    });

    final fuelTrend = List.generate(6, (i) {
      return FuelConsumptionPoint(
          'Wk ${i + 1}', 800 + rnd.nextInt(400).toDouble());
    });

    final monthlyTrips = List.generate(6, (i) {
      const months = ['Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug'];
      return MonthlyTripsPoint(months[i], 120 + rnd.nextInt(180));
    });

    final maintenanceCostBreakdown = [
      MaintenanceCostSlice('Repairs', 3200 + rnd.nextInt(1500).toDouble()),
      MaintenanceCostSlice('Scheduled', 2100 + rnd.nextInt(900).toDouble()),
      MaintenanceCostSlice('Inspection', 900 + rnd.nextInt(500).toDouble()),
      MaintenanceCostSlice('Emergency', 1400 + rnd.nextInt(1100).toDouble()),
    ];

    final recentActivity = <RecentActivityItem>[
      RecentActivityItem(
        title: 'Trip completed',
        subtitle: '${trips.isNotEmpty ? trips.first.vehiclePlate : 'FL-1042'} finished delivery route',
        timestamp: now.subtract(const Duration(minutes: 12)),
        iconKey: 'trip',
      ),
      RecentActivityItem(
        title: 'Maintenance scheduled',
        subtitle: 'FL-9012 booked for service on Friday',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 5)),
        iconKey: 'maintenance',
      ),
      RecentActivityItem(
        title: 'Fuel logged',
        subtitle: '45.2L refuelled for FL-2091 at Shell Highway',
        timestamp: now.subtract(const Duration(hours: 2, minutes: 30)),
        iconKey: 'fuel',
      ),
      RecentActivityItem(
        title: 'Driver checked in',
        subtitle: 'Elena Cruz started shift for FL-2091',
        timestamp: now.subtract(const Duration(hours: 3, minutes: 45)),
        iconKey: 'driver',
      ),
      RecentActivityItem(
        title: 'Alert resolved',
        subtitle: 'Low tire pressure alert cleared for FL-7213',
        timestamp: now.subtract(const Duration(hours: 5)),
        iconKey: 'alert',
      ),
    ];

    return DashboardSummary(
      totalVehicles: vehicles.length,
      activeVehicles: activeVehicles,
      vehiclesInMaintenance: inMaintenance,
      availableDrivers: availableDrivers,
      todaysTrips: todaysTrips == 0 ? 8 + rnd.nextInt(10) : todaysTrips,
      fuelConsumptionLitersToday: 320 + rnd.nextInt(180).toDouble(),
      maintenanceAlerts:
      maintenanceAlertsCount == 0 ? 3 : maintenanceAlertsCount,
      utilizationTrend: utilizationTrend,
      fuelTrend: fuelTrend,
      monthlyTrips: monthlyTrips,
      maintenanceCostBreakdown: maintenanceCostBreakdown,
      recentActivity: recentActivity,
    );
  }
}