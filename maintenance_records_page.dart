import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/filter_bottom_sheet.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/maintenance_record.dart';
import '../cubit/maintenance_cubit.dart';

BadgeStatus maintenanceStatusToBadge(MaintenanceStatus status) {
  switch (status) {
    case MaintenanceStatus.completed:
      return BadgeStatus.success;
    case MaintenanceStatus.inProgress:
      return BadgeStatus.info;
    case MaintenanceStatus.upcoming:
      return BadgeStatus.warning;
    case MaintenanceStatus.overdue:
      return BadgeStatus.danger;
  }
}

class MaintenanceRecordsPage extends StatefulWidget {
  const MaintenanceRecordsPage({super.key});

  @override
  State<MaintenanceRecordsPage> createState() =>
      _MaintenanceRecordsPageState();
}

class _MaintenanceRecordsPageState extends State<MaintenanceRecordsPage> {
  @override
  void initState() {
    super.initState();
    context.read<MaintenanceCubit>().loadRecords();
  }

  void _openFilterSheet(MaintenanceStatus? current) {
    final cubit = context.read<MaintenanceCubit>();
    MaintenanceStatus? selected = current;
    showAppBottomSheet(
      context: context,
      title: 'Filter Maintenance',
      child: StatefulBuilder(
        builder: (context, setState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Status', style: AppTextStyles.subtitle),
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
                  ...MaintenanceStatus.values.map((s) => FilterChipOption(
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
                    cubit.filterByStatus(selected);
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

  Future<void> _confirmAndComplete(BuildContext context, MaintenanceRecord r) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusMd)),
        title: const Text('Mark as Completed?'),
        content: Text('Confirm that "${r.title}" for ${r.vehiclePlate} has been completed.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirm')),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maintenance record marked as completed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Maintenance Records')),
      body: BlocBuilder<MaintenanceCubit, MaintenanceState>(
        builder: (context, state) {
          if (state is MaintenanceLoading) return const SkeletonCardList();
          if (state is MaintenanceError) {
            return ErrorStateWidget(
              message: state.message,
              onRetry: () => context.read<MaintenanceCubit>().loadRecords(),
            );
          }
          final loaded = state as MaintenanceLoaded;
          return Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.screenPadding),
            child: Column(
              children: [
                const SizedBox(height: 12),
                AppSearchBar(
                  hint: 'Search plate or service type',
                  onChanged: context.read<MaintenanceCubit>().search,
                  onFilterTap: () => _openFilterSheet(loaded.statusFilter),
                  showFilterDot: loaded.statusFilter != null,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: loaded.records.isEmpty
                      ? const EmptyStateWidget(
                    icon: Icons.build_outlined,
                    title: 'No maintenance records',
                    message: 'No records match your search or filter.',
                  )
                      : RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      await context
                          .read<MaintenanceCubit>()
                          .loadRecords(isRefresh: true);
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: loaded.records.length,
                      separatorBuilder: (_, __) =>
                      const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final r = loaded.records[index];
                        return _MaintenanceCard(
                          record: r,
                          onTap: () {
                            if (r.status != MaintenanceStatus.completed) {
                              _confirmAndComplete(context, r);
                            }
                          },
                        );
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

class _MaintenanceCard extends StatelessWidget {
  final MaintenanceRecord record;
  final VoidCallback onTap;
  const _MaintenanceCard({required this.record, required this.onTap});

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
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.warningBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.handyman_rounded, color: AppColors.warning),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(record.title,
                        style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(record.vehiclePlate, style: AppTextStyles.bodySmall),
                        const SizedBox(width: 8),
                        Text('· ${record.type.label}', style: AppTextStyles.caption),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(DateFormatter.shortDate(record.date), style: AppTextStyles.caption),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusBadge(
                      label: record.status.label,
                      status: maintenanceStatusToBadge(record.status)),
                  const SizedBox(height: 6),
                  Text('\$${record.cost.toStringAsFixed(0)}',
                      style: AppTextStyles.bodySmall
                          .copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}