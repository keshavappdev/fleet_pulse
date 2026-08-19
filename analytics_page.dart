import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../../dashboard/presentation/cubit/dashboard_state.dart';
import '../../../dashboard/presentation/widgets/fleet_utilization_chart.dart';
import '../../../dashboard/presentation/widgets/fuel_consumption_chart.dart';
import '../../../dashboard/presentation/widgets/monthly_trips_chart.dart';
import '../../../dashboard/presentation/widgets/maintenance_cost_chart.dart';

/// A deeper analytics view built on top of the same DashboardCubit /
/// summary data, presented with extra KPI framing and full-width charts.
class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  @override
  void initState() {
    super.initState();
    context.read<DashboardCubit>().loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return ListView(
              padding: const EdgeInsets.all(AppDimens.screenPadding),
              children: const [
                SkeletonBox(height: 180, radius: 16),
                SizedBox(height: 12),
                SkeletonBox(height: 180, radius: 16),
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
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Fleet Performance Score',
                                style: AppTextStyles.body
                                    .copyWith(color: Colors.white.withOpacity(0.85))),
                            const SizedBox(height: 6),
                            Text('87 / 100',
                                style: AppTextStyles.h1.copyWith(color: Colors.white)),
                            const SizedBox(height: 4),
                            Text('Above industry average of 74',
                                style: AppTextStyles.caption
                                    .copyWith(color: Colors.white.withOpacity(0.75))),
                          ],
                        ),
                      ),
                      const Icon(Icons.insights_rounded,
                          color: Colors.white, size: 48),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Fleet Utilization'),
                const SizedBox(height: 10),
                FleetUtilizationChart(data: summary.utilizationTrend),
                const SizedBox(height: 16),
                const SectionHeader(title: 'Fuel Consumption'),
                const SizedBox(height: 10),
                FuelConsumptionChart(data: summary.fuelTrend),
                const SizedBox(height: 16),
                const SectionHeader(title: 'Trip Volume'),
                const SizedBox(height: 10),
                MonthlyTripsChart(data: summary.monthlyTrips),
                const SizedBox(height: 16),
                const SectionHeader(title: 'Maintenance Spend'),
                const SizedBox(height: 10),
                MaintenanceCostChart(data: summary.maintenanceCostBreakdown),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }
}