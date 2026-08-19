import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/dashboard_summary.dart';

({IconData icon, Color color}) _activityVisual(String key) {
  switch (key) {
    case 'trip':
      return (icon: Icons.route_rounded, color: AppColors.info);
    case 'maintenance':
      return (icon: Icons.build_rounded, color: AppColors.warning);
    case 'fuel':
      return (icon: Icons.local_gas_station_rounded, color: AppColors.success);
    case 'driver':
      return (icon: Icons.person_rounded, color: AppColors.primary);
    case 'alert':
      return (icon: Icons.notifications_active_rounded, color: AppColors.danger);
    default:
      return (icon: Icons.circle_notifications_rounded, color: AppColors.textTertiary);
  }
}

class RecentActivityList extends StatelessWidget {
  final List<RecentActivityItem> items;
  const RecentActivityList({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 14, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: List.generate(items.length, (i) {
          final item = items[i];
          final visual = _activityVisual(item.iconKey);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: visual.color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(visual.icon, size: 16, color: visual.color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title,
                              style: AppTextStyles.bodySmall
                                  .copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(item.subtitle, style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                    Text(DateFormatter.relative(item.timestamp),
                        style: AppTextStyles.caption),
                  ],
                ),
              ),
              if (i != items.length - 1)
                const Divider(height: 1, indent: 46),
            ],
          );
        }),
      ),
    );
  }
}