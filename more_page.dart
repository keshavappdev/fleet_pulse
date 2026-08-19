import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../drivers/presentation/pages/driver_list_page.dart';
import '../../../fuel/presentation/pages/fuel_records_page.dart';
import '../../../maintenance/presentation/pages/maintenance_records_page.dart';
import '../../../alerts/presentation/pages/alerts_page.dart';
import '../../../../injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../drivers/presentation/cubit/driver_list_cubit.dart';
import '../../../fuel/presentation/cubit/fuel_cubit.dart';
import '../../../maintenance/presentation/cubit/maintenance_cubit.dart';
import '../../../alerts/presentation/cubit/alerts_cubit.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <_MoreItem>[
      _MoreItem(
        icon: Icons.people_alt_rounded,
        label: 'Drivers',
        subtitle: 'Manage driver profiles & assignments',
        color: AppColors.primary,
        builder: () => BlocProvider(
          create: (_) => sl<DriverListCubit>(),
          child: const DriverListPage(),
        ),
      ),
      _MoreItem(
        icon: Icons.local_gas_station_rounded,
        label: 'Fuel Records',
        subtitle: 'Track refueling and fuel spend',
        color: AppColors.success,
        builder: () => BlocProvider(
          create: (_) => sl<FuelCubit>(),
          child: const FuelRecordsPage(),
        ),
      ),
      _MoreItem(
        icon: Icons.build_rounded,
        label: 'Maintenance',
        subtitle: 'Service history and scheduling',
        color: AppColors.warning,
        builder: () => BlocProvider(
          create: (_) => sl<MaintenanceCubit>(),
          child: const MaintenanceRecordsPage(),
        ),
      ),
      _MoreItem(
        icon: Icons.notifications_active_rounded,
        label: 'Alerts',
        subtitle: 'Critical notifications & warnings',
        color: AppColors.danger,
        builder: () => BlocProvider(
          create: (_) => sl<AlertsCubit>(),
          child: const AlertsPage(),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.all(AppDimens.screenPadding),
        children: [
          Text('Fleet Management', style: AppTextStyles.subtitle),
          const SizedBox(height: 12),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => item.builder()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: item.color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(item.icon, color: item.color),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.label, style: AppTextStyles.h3),
                            const SizedBox(height: 2),
                            Text(item.subtitle, style: AppTextStyles.bodySmall),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          color: AppColors.textTertiary),
                    ],
                  ),
                ),
              ),
            ),
          )),
          const SizedBox(height: 20),
          Text('App', style: AppTextStyles.subtitle),
          const SizedBox(height: 12),
          _simpleTile(Icons.person_outline_rounded, 'Profile & Settings'),
          _simpleTile(Icons.help_outline_rounded, 'Help & Support'),
          _simpleTile(Icons.info_outline_rounded, 'About FleetPulse'),
        ],
      ),
    );
  }

  Widget _simpleTile(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textSecondary),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: AppTextStyles.body)),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _MoreItem {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final Widget Function() builder;

  _MoreItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.builder,
  });
}