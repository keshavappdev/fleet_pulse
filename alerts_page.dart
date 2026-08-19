import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/filter_bottom_sheet.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/alert.dart';
import '../cubit/alerts_cubit.dart';

({Color bg, Color fg, IconData icon}) _severityVisuals(AlertSeverity s) {
  switch (s) {
    case AlertSeverity.critical:
      return (bg: AppColors.dangerBg, fg: AppColors.danger, icon: Icons.error_rounded);
    case AlertSeverity.warning:
      return (bg: AppColors.warningBg, fg: AppColors.warning, icon: Icons.warning_rounded);
    case AlertSeverity.info:
      return (bg: AppColors.infoBg, fg: AppColors.info, icon: Icons.info_rounded);
  }
}

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  @override
  void initState() {
    super.initState();
    context.read<AlertsCubit>().loadAlerts();
  }

  void _openFilterSheet(AlertSeverity? current) {
    final cubit = context.read<AlertsCubit>();
    AlertSeverity? selected = current;
    showAppBottomSheet(
      context: context,
      title: 'Filter Alerts',
      child: StatefulBuilder(
        builder: (context, setState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Severity', style: AppTextStyles.subtitle),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChipOption(
                    label: 'All',
                    selected: selected == null,
                    onTap: () => setState(() => selected = null),
                  ),
                  ...AlertSeverity.values.map((s) => FilterChipOption(
                    label: s.label,
                    selected: selected == s,
                    onTap: () => setState(() => selected = s),
                  )),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    cubit.filterBySeverity(selected);
                    Navigator.pop(context);
                  },
                  child: const Text('Apply'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts & Notifications'),
        actions: [
          BlocBuilder<AlertsCubit, AlertsState>(
            builder: (context, state) {
              if (state is! AlertsLoaded || state.unreadCount == 0) {
                return const SizedBox.shrink();
              }
              return TextButton(
                onPressed: () {
                  context.read<AlertsCubit>().markAllAsRead();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All alerts marked as read')),
                  );
                },
                child: const Text('Mark all read'),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<AlertsCubit, AlertsState>(
        builder: (context, state) {
          if (state is AlertsLoading) return const SkeletonCardList();
          if (state is AlertsError) {
            return ErrorStateWidget(
              message: state.message,
              onRetry: () => context.read<AlertsCubit>().loadAlerts(),
            );
          }
          final loaded = state as AlertsLoaded;
          return Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.screenPadding),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${loaded.unreadCount} unread of ${loaded.alerts.length}',
                        style: AppTextStyles.bodySmall,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _openFilterSheet(loaded.severityFilter),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.tune_rounded, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              loaded.severityFilter?.label ?? 'All Severities',
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: loaded.alerts.isEmpty
                      ? const EmptyStateWidget(
                    icon: Icons.notifications_off_outlined,
                    title: 'No alerts',
                    message: 'You\'re all caught up! No alerts to show.',
                  )
                      : RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      await context
                          .read<AlertsCubit>()
                          .loadAlerts(isRefresh: true);
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: loaded.alerts.length,
                      separatorBuilder: (_, __) =>
                      const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final alert = loaded.alerts[index];
                        return _AlertCard(alert: alert);
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final AppAlert alert;
  const _AlertCard({required this.alert});

  @override
  Widget build(BuildContext context) {
    final visuals = _severityVisuals(alert.severity);
    return Dismissible(
      key: ValueKey(alert.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) {
        context.read<AlertsCubit>().dismiss(alert.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${alert.title}" dismissed')),
        );
      },
      child: Material(
        color: alert.isRead ? AppColors.surface : AppColors.primaryLight.withOpacity(0.35),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          onTap: () => context.read<AlertsCubit>().markAsRead(alert.id),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration:
                  BoxDecoration(color: visuals.bg, borderRadius: BorderRadius.circular(11)),
                  child: Icon(visuals.icon, color: visuals.fg, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(alert.title,
                                style: AppTextStyles.body
                                    .copyWith(fontWeight: FontWeight.w700)),
                          ),
                          if (!alert.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(left: 6, top: 4),
                              decoration: const BoxDecoration(
                                  color: AppColors.primary, shape: BoxShape.circle),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(alert.message, style: AppTextStyles.bodySmall),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(alert.category.label, style: AppTextStyles.caption),
                          const SizedBox(width: 10),
                          Text('·', style: AppTextStyles.caption),
                          const SizedBox(width: 10),
                          Text(DateFormatter.relative(alert.timestamp),
                              style: AppTextStyles.caption),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}