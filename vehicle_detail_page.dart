import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/vehicle.dart';
import '../cubit/vehicle_detail_cubit.dart';
import '../widgets/vehicle_card.dart';
import '../widgets/vehicle_map_simulation.dart';
import '../../../../injection_container.dart';

class VehicleDetailPage extends StatelessWidget {
  final String vehicleId;
  const VehicleDetailPage({super.key, required this.vehicleId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<VehicleDetailCubit>()..loadVehicle(vehicleId),
      child: const _VehicleDetailView(),
    );
  }
}

class _VehicleDetailView extends StatelessWidget {
  const _VehicleDetailView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vehicle Details')),
      body: BlocBuilder<VehicleDetailCubit, VehicleDetailState>(
        builder: (context, state) {
          if (state is VehicleDetailLoading) {
            return ListView(
              padding: const EdgeInsets.all(AppDimens.screenPadding),
              children: const [
                SkeletonBox(height: 120, radius: 20),
                SizedBox(height: 16),
                SkeletonBox(height: 240, radius: 16),
                SizedBox(height: 16),
                SkeletonBox(height: 100, radius: 16),
              ],
            );
          }
          if (state is VehicleDetailError) {
            return ErrorStateWidget(
              message: state.message,
              onRetry: () {},
            );
          }
          final vehicle = (state as VehicleDetailLoaded).vehicle;
          return _VehicleDetailContent(vehicle: vehicle);
        },
      ),
    );
  }
}

class _VehicleDetailContent extends StatelessWidget {
  final Vehicle vehicle;
  const _VehicleDetailContent({required this.vehicle});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppDimens.screenPadding),
      children: [
        _HeaderCard(vehicle: vehicle),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Live Location'),
        const SizedBox(height: 10),
        VehicleMapSimulation(vehicle: vehicle),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Vehicle Health'),
        const SizedBox(height: 10),
        _HealthGrid(vehicle: vehicle),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Service Schedule'),
        const SizedBox(height: 10),
        _ServiceInfo(vehicle: vehicle),
        const SizedBox(height: 20),
        SectionHeader(
          title: 'Recent Trips',
          actionLabel: 'View all',
          onAction: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Opening trip history…')),
            );
          },
        ),
        const SizedBox(height: 10),
        _MockRecentTrips(vehicleId: vehicle.id),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Maintenance History'),
        const SizedBox(height: 10),
        _MockMaintenanceHistory(),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Fuel History'),
        const SizedBox(height: 10),
        _MockFuelHistory(),
        const SizedBox(height: 30),
      ],
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final Vehicle vehicle;
  const _HeaderCard({required this.vehicle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        boxShadow: const [
          BoxShadow(
              color: Color(0x333B5BFD), blurRadius: 20, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(vehicleTypeIcon(vehicle.type),
                    color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vehicle.plateNumber,
                        style: AppTextStyles.h1.copyWith(color: Colors.white)),
                    Text('${vehicle.make} ${vehicle.model} · ${vehicle.year}',
                        style: AppTextStyles.body
                            .copyWith(color: Colors.white.withOpacity(0.85))),
                  ],
                ),
              ),
              StatusBadge(
                label: vehicle.status.label,
                status: statusToBadge(vehicle.status),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _headerStat(Icons.local_gas_station_rounded,
                  '${vehicle.fuelLevel.toInt()}%', 'Fuel Level'),
              _divider(),
              _headerStat(Icons.speed_rounded,
                  '${(vehicle.mileage / 1000).toStringAsFixed(1)}k km', 'Mileage'),
              _divider(),
              _headerStat(Icons.person_rounded,
                  vehicle.assignedDriverName ?? '—', 'Driver'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _divider() => Container(
    width: 1,
    height: 34,
    color: Colors.white.withOpacity(0.2),
    margin: const EdgeInsets.symmetric(horizontal: 10),
  );

  Widget _headerStat(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.85), size: 18),
          const SizedBox(height: 6),
          Text(value,
              style: AppTextStyles.h3.copyWith(color: Colors.white),
              overflow: TextOverflow.ellipsis),
          Text(label,
              style: AppTextStyles.caption
                  .copyWith(color: Colors.white.withOpacity(0.7))),
        ],
      ),
    );
  }
}

class _HealthGrid extends StatelessWidget {
  final Vehicle vehicle;
  const _HealthGrid({required this.vehicle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _healthRow('Engine Health', vehicle.odometerHealth, AppColors.success),
          const SizedBox(height: 14),
          _healthRow('Fuel Level', vehicle.fuelLevel,
              vehicle.fuelLevel < 30 ? AppColors.danger : AppColors.primary),
        ],
      ),
    );
  }

  Widget _healthRow(String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTextStyles.bodySmall),
            Text('${value.toInt()}%',
                style: AppTextStyles.bodySmall
                    .copyWith(fontWeight: FontWeight.w700, color: color)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value / 100),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, val, _) => LinearProgressIndicator(
              value: val,
              minHeight: 8,
              backgroundColor: AppColors.surfaceAlt,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
      ],
    );
  }
}

class _ServiceInfo extends StatelessWidget {
  final Vehicle vehicle;
  const _ServiceInfo({required this.vehicle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _infoTile(
            icon: Icons.build_circle_outlined,
            label: 'Last Service',
            value: DateFormatter.shortDate(vehicle.lastServiceDate),
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _infoTile(
            icon: Icons.event_available_rounded,
            label: 'Next Service',
            value: DateFormatter.shortDate(vehicle.nextServiceDate),
            color: vehicle.isServiceDue ? AppColors.danger : AppColors.success,
          ),
        ),
      ],
    );
  }

  Widget _infoTile(
      {required IconData icon,
        required String label,
        required String value,
        required Color color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 10),
          Text(value,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _MockRecentTrips extends StatelessWidget {
  final String vehicleId;
  const _MockRecentTrips({required this.vehicleId});

  @override
  Widget build(BuildContext context) {
    final trips = [
      ('Warehouse A → Client Hub', '42.3 km', '1h 12m'),
      ('Depot 3 → Sector 21', '18.7 km', '35m'),
      ('Airport Cargo → Depot 1', '65.1 km', '1h 48m'),
    ];
    return Column(
      children: trips
          .map((t) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.infoBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.route_rounded,
                  size: 16, color: AppColors.info),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(t.$1,
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textPrimary)),
            ),
            Text(t.$2, style: AppTextStyles.caption),
            const SizedBox(width: 10),
            Text(t.$3, style: AppTextStyles.caption),
          ],
        ),
      ))
          .toList(),
    );
  }
}

class _MockMaintenanceHistory extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = [
      ('Oil Change & Filter', '\$85', BadgeStatus.success),
      ('Brake Pad Replacement', '\$210', BadgeStatus.success),
      ('Tire Rotation', '\$40', BadgeStatus.success),
    ];
    return Column(
      children: items
          .map((m) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.handyman_rounded,
                size: 18, color: AppColors.warning),
            const SizedBox(width: 12),
            Expanded(
                child: Text(m.$1, style: AppTextStyles.bodySmall)),
            Text(m.$2,
                style: AppTextStyles.bodySmall
                    .copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(width: 8),
            StatusBadge(label: 'Completed', status: m.$3),
          ],
        ),
      ))
          .toList(),
    );
  }
}

class _MockFuelHistory extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = [
      ('Aug 14', '45.2 L', '\$68.40'),
      ('Aug 07', '38.9 L', '\$59.10'),
      ('Jul 30', '41.5 L', '\$62.75'),
    ];
    return Column(
      children: items
          .map((f) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.local_gas_station_rounded,
                size: 18, color: AppColors.primary),
            const SizedBox(width: 12),
            Text(f.$1, style: AppTextStyles.bodySmall),
            const Spacer(),
            Text(f.$2, style: AppTextStyles.bodySmall),
            const SizedBox(width: 12),
            Text(f.$3,
                style: AppTextStyles.bodySmall
                    .copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      ))
          .toList(),
    );
  }
}