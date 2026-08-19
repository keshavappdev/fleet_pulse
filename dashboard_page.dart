import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/section_header.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../widgets/fleet_utilization_chart.dart';
import '../widgets/fuel_consumption_chart.dart';
import '../widgets/monthly_trips_chart.dart';
import '../widgets/maintenance_cost_chart.dart';
import '../widgets/recent_activity_list.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<DashboardCubit>().loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isTablet = width >= AppDimens.tabletBreakpoint;

    return Scaffold(
      appBar: AppBar(
        title: const Text('FleetPulse'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {},
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return ListView(
              padding: const EdgeInsets.all(AppDimens.screenPadding),
              children: const [
                SkeletonBox(height: 100, radius: 16),
                SizedBox(height: 12),
                SkeletonBox(height: 100, radius: 16),
                SizedBox(height: 12),
                SkeletonBox(height: 200, radius: 16),
              ],
            );
          }
          if (state is DashboardError) {
            return ErrorStateWidget(
              message: state.message,
              onRetry: () => context.read<DashboardCubit>().loadDashboard(),
            );
          }
          final summary = (state as DashboardLoaded).summary;

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              await context.read<DashboardCubit>().loadDashboard(isRefresh: true);
            },
            child: ListView(
              padding: const EdgeInsets.all(AppDimens.screenPadding),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Text('Welcome back 👋', style: AppTextStyles.bodySmall),
                const SizedBox(height: 2),
                Text('Fleet Overview', style: AppTextStyles.h1),
                const SizedBox(height: 20),

                // KPI Grid — responsive: 2 cols phone, 4 cols tablet
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: isTablet ? 4 : 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: isTablet ? 1.3 : 1.15,
                  children: [
                    StatCard(
                      title: 'Total Vehicles',
                      value: '${summary.totalVehicles}',
                      icon: Icons.local_shipping_rounded,
                      accentColor: AppColors.primary,
                    ),
                    StatCard(
                      title: 'Active Vehicles',
                      value: '${summary.activeVehicles}',
                      icon: Icons.check_circle_rounded,
                      accentColor: AppColors.success,
                      trendLabel: '+4.2%',
                      isPositiveTrend: true,
                    ),
                    StatCard(
                      title: 'In Maintenance',
                      value: '${summary.vehiclesInMaintenance}',
                      icon: Icons.build_rounded,
                      accentColor: AppColors.warning,
                    ),
                    StatCard(
                      title: 'Available Drivers',
                      value: '${summary.availableDrivers}',
                      icon: Icons.people_alt_rounded,
                      accentColor: AppColors.info,
                    ),
                    StatCard(
                      title: 'Today\'s Trips',
                      value: '${summary.todaysTrips}',
                      icon: Icons.route_rounded,
                      accentColor: AppColors.primary,
                      trendLabel: '+12%',
                      isPositiveTrend: true,
                    ),
                    StatCard(
                      title: 'Fuel Today',
                      value: '${summary.fuelConsumptionLitersToday.toInt()} L',
                      icon: Icons.local_gas_station_rounded,
                      accentColor: AppColors.success,
                    ),
                    StatCard(
                      title: 'Maintenance Alerts',
                      value: '${summary.maintenanceAlerts}',
                      icon: Icons.warning_amber_rounded,
                      accentColor: AppColors.danger,
                      trendLabel: '-2',
                      isPositiveTrend: true,
                    ),
                    StatCard(
                      title: 'Fleet Health',
                      value: '87%',
                      icon: Icons.favorite_rounded,
                      accentColor: AppColors.primary,
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                const SectionHeader(title: 'Analytics'),
                const SizedBox(height: 12),

                // Charts — responsive layout
                if (isTablet)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                          child: FleetUtilizationChart(
                              data: summary.utilizationTrend)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: FuelConsumptionChart(data: summary.fuelTrend)),
                    ],
                  )
                else ...[
                  FleetUtilizationChart(data: summary.utilizationTrend),
                  const SizedBox(height: 12),
                  FuelConsumptionChart(data: summary.fuelTrend),
                ],
                const SizedBox(height: 12),
                if (isTablet)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                          child: MonthlyTripsChart(data: summary.monthlyTrips)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: MaintenanceCostChart(
                              data: summary.maintenanceCostBreakdown)),
                    ],
                  )
                else ...[
                  MonthlyTripsChart(data: summary.monthlyTrips),
                  const SizedBox(height: 12),
                  MaintenanceCostChart(data: summary.maintenanceCostBreakdown),
                ],

                const SizedBox(height: 24),
                const SectionHeader(title: 'Recent Activity'),
                const SizedBox(height: 12),
                RecentActivityList(items: summary.recentActivity),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }
}