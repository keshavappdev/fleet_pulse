import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/vehicle.dart';

IconData vehicleTypeIcon(String type) {
  switch (type) {
    case 'Truck':
      return Icons.local_shipping_rounded;
    case 'Van':
      return Icons.airport_shuttle_rounded;
    case 'Pickup':
      return Icons.fire_truck_rounded;
    case 'SUV':
      return Icons.directions_car_filled_rounded;
    default:
      return Icons.directions_car_rounded;
  }
}

BadgeStatus statusToBadge(VehicleStatus status) {
  switch (status) {
    case VehicleStatus.active:
      return BadgeStatus.success;
    case VehicleStatus.idle:
      return BadgeStatus.info;
    case VehicleStatus.maintenance:
      return BadgeStatus.warning;
    case VehicleStatus.offline:
      return BadgeStatus.neutral;
  }
}

class VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final VoidCallback onTap;

  const VehicleCard({super.key, required this.vehicle, required this.onTap});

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
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(vehicleTypeIcon(vehicle.type),
                    color: AppColors.primary, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(vehicle.plateNumber, style: AppTextStyles.h3),
                        const SizedBox(width: 8),
                        StatusBadge(
                          label: vehicle.status.label,
                          status: statusToBadge(vehicle.status),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('${vehicle.make} ${vehicle.model} · ${vehicle.year}',
                        style: AppTextStyles.bodySmall),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.local_gas_station_rounded,
                            size: 14, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text('${vehicle.fuelLevel.toInt()}%',
                            style: AppTextStyles.caption),
                        const SizedBox(width: 12),
                        Icon(Icons.person_rounded,
                            size: 14, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            vehicle.assignedDriverName ?? 'Unassigned',
                            style: AppTextStyles.caption,
                            overflow: TextOverflow.ellipsis,
                          ),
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