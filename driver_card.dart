import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/driver.dart';

BadgeStatus driverStatusToBadge(DriverStatus status) {
  switch (status) {
    case DriverStatus.onDuty:
      return BadgeStatus.success;
    case DriverStatus.offDuty:
      return BadgeStatus.neutral;
    case DriverStatus.onLeave:
      return BadgeStatus.info;
    case DriverStatus.suspended:
      return BadgeStatus.danger;
  }
}

class DriverCard extends StatelessWidget {
  final Driver driver;
  final VoidCallback onTap;

  const DriverCard({super.key, required this.driver, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primaryLight,
                child: Text(
                  driver.avatarInitials,
                  style: AppTextStyles.h3.copyWith(color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(driver.name,
                              style: AppTextStyles.h3,
                              overflow: TextOverflow.ellipsis),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(
                          label: driver.status.label,
                          status: driverStatusToBadge(driver.status),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 14, color: AppColors.warning),
                        const SizedBox(width: 2),
                        Text(driver.rating.toStringAsFixed(1),
                            style: AppTextStyles.caption),
                        const SizedBox(width: 12),
                        Icon(Icons.local_shipping_rounded,
                            size: 14, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text(
                          driver.assignedVehiclePlate ?? 'Unassigned',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}