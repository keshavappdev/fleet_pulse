import 'package:equatable/equatable.dart';

class FleetUtilizationPoint extends Equatable {
  final String label; // e.g. "Mon"
  final double utilizationPercent;
  const FleetUtilizationPoint(this.label, this.utilizationPercent);
  @override
  List<Object?> get props => [label, utilizationPercent];
}

class FuelConsumptionPoint extends Equatable {
  final String label; // e.g. "Week 1"
  final double liters;
  const FuelConsumptionPoint(this.label, this.liters);
  @override
  List<Object?> get props => [label, liters];
}

class MonthlyTripsPoint extends Equatable {
  final String label; // e.g. "Jan"
  final int trips;
  const MonthlyTripsPoint(this.label, this.trips);
  @override
  List<Object?> get props => [label, trips];
}

class MaintenanceCostSlice extends Equatable {
  final String category; // e.g. "Repairs"
  final double cost;
  const MaintenanceCostSlice(this.category, this.cost);
  @override
  List<Object?> get props => [category, cost];
}

class RecentActivityItem extends Equatable {
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final String iconKey; // maps to an icon in the widget layer

  const RecentActivityItem({
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.iconKey,
  });

  @override
  List<Object?> get props => [title, subtitle, timestamp, iconKey];
}

class DashboardSummary extends Equatable {
  final int totalVehicles;
  final int activeVehicles;
  final int vehiclesInMaintenance;
  final int availableDrivers;
  final int todaysTrips;
  final double fuelConsumptionLitersToday;
  final int maintenanceAlerts;

  final List<FleetUtilizationPoint> utilizationTrend;
  final List<FuelConsumptionPoint> fuelTrend;
  final List<MonthlyTripsPoint> monthlyTrips;
  final List<MaintenanceCostSlice> maintenanceCostBreakdown;
  final List<RecentActivityItem> recentActivity;

  const DashboardSummary({
    required this.totalVehicles,
    required this.activeVehicles,
    required this.vehiclesInMaintenance,
    required this.availableDrivers,
    required this.todaysTrips,
    required this.fuelConsumptionLitersToday,
    required this.maintenanceAlerts,
    required this.utilizationTrend,
    required this.fuelTrend,
    required this.monthlyTrips,
    required this.maintenanceCostBreakdown,
    required this.recentActivity,
  });

  @override
  List<Object?> get props => [
    totalVehicles,
    activeVehicles,
    vehiclesInMaintenance,
    availableDrivers,
    todaysTrips,
    fuelConsumptionLitersToday,
    maintenanceAlerts,
    utilizationTrend,
    fuelTrend,
    monthlyTrips,
    maintenanceCostBreakdown,
    recentActivity,
  ];
}