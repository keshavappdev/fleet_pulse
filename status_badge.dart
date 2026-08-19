import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

enum BadgeStatus { success, warning, danger, info, neutral }

class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeStatus status;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.status,
    this.icon,
  });

  ({Color bg, Color fg}) _colors() {
    switch (status) {
      case BadgeStatus.success:
        return (bg: AppColors.successBg, fg: AppColors.success);
      case BadgeStatus.warning:
        return (bg: AppColors.warningBg, fg: AppColors.warning);
      case BadgeStatus.danger:
        return (bg: AppColors.dangerBg, fg: AppColors.danger);
      case BadgeStatus.info:
        return (bg: AppColors.infoBg, fg: AppColors.info);
      case BadgeStatus.neutral:
        return (bg: AppColors.neutralBg, fg: AppColors.neutralText);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: c.fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label, style: AppTextStyles.badge.copyWith(color: c.fg)),
        ],
      ),
    );
  }
}