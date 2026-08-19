import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/driver.dart';
import '../cubit/driver_detail_cubit.dart';
import '../widgets/driver_card.dart';
import '../../../../injection_container.dart';
import '../../../../core/widgets/status_badge.dart';

class DriverDetailPage extends StatelessWidget {
  final String driverId;
  const DriverDetailPage({super.key, required this.driverId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DriverDetailCubit>()..loadDriver(driverId),
      child: Scaffold(
        appBar: AppBar(title: const Text('Driver Profile')),
        body: BlocBuilder<DriverDetailCubit, DriverDetailState>(
          builder: (context, state) {
            if (state is DriverDetailLoading) {
              return ListView(
                padding: const EdgeInsets.all(AppDimens.screenPadding),
                children: const [
                  SkeletonBox(height: 160, radius: 20),
                  SizedBox(height: 16),
                  SkeletonBox(height: 100, radius: 16),
                ],
              );
            }
            if (state is DriverDetailError) {
              return ErrorStateWidget(message: state.message, onRetry: () {});
            }
            final driver = (state as DriverDetailLoaded).driver;
            return _DriverDetailContent(driver: driver);
          },
        ),
      ),
    );
  }
}

class _DriverDetailContent extends StatelessWidget {
  final Driver driver;
  const _DriverDetailContent({required this.driver});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppDimens.screenPadding),
      children: [
        _ProfileHeader(driver: driver),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Performance'),
        const SizedBox(height: 10),
        _PerformanceGrid(driver: driver),
        const SizedBox(height: 20),
        const SectionHeader(title: 'License & Contact'),
        const SizedBox(height: 10),
        _ContactInfo(driver: driver),
        const SizedBox(height: 30),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final Driver driver;
  const _ProfileHeader({required this.driver});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.primaryLight,
            child: Text(driver.avatarInitials,
                style: AppTextStyles.h1.copyWith(color: AppColors.primary)),
          ),
          const SizedBox(height: 14),
          Text(driver.name, style: AppTextStyles.h2),
          const SizedBox(height: 6),
          StatusBadge(
            label: driver.status.label,
            status: driverStatusToBadge(driver.status),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _stat(Icons.star_rounded, driver.rating.toStringAsFixed(1), 'Rating'),
              _stat(Icons.route_rounded, '${driver.totalTrips}', 'Trips'),
              _stat(Icons.shield_rounded, '${driver.safetyScore.toInt()}',
                  'Safety Score'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(height: 6),
        Text(value, style: AppTextStyles.h3),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}

class _PerformanceGrid extends StatelessWidget {
  final Driver driver;
  const _PerformanceGrid({required this.driver});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _tile('Total Distance',
              '${(driver.totalDistanceKm / 1000).toStringAsFixed(1)}k km',
              Icons.map_rounded),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _tile('Assigned Vehicle',
              driver.assignedVehiclePlate ?? 'None', Icons.local_shipping_rounded),
        ),
      ],
    );
  }

  Widget _tile(String label, String value, IconData icon) {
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
          Icon(icon, color: AppColors.primary, size: 20),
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

class _ContactInfo extends StatelessWidget {
  final Driver driver;
  const _ContactInfo({required this.driver});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _row(Icons.badge_rounded, 'License Number', driver.licenseNumber),
          const Divider(height: 24),
          _row(
            Icons.event_busy_rounded,
            'License Expiry',
            DateFormatter.shortDate(driver.licenseExpiry),
            valueColor:
            driver.isLicenseExpiringSoon ? AppColors.danger : null,
          ),
          const Divider(height: 24),
          _row(Icons.phone_rounded, 'Phone', driver.phone),
          const Divider(height: 24),
          _row(Icons.email_rounded, 'Email', driver.email),
          const Divider(height: 24),
          _row(Icons.calendar_today_rounded, 'Joined',
              DateFormatter.shortDate(driver.joinedDate)),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value, {Color? valueColor}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textTertiary),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: AppTextStyles.bodySmall)),
        Text(value,
            style: AppTextStyles.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
                color: valueColor ?? AppColors.textPrimary)),
      ],
    );
  }
}