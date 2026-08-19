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
import '../../domain/entities/trip.dart';
import '../cubit/trip_cubit.dart';

BadgeStatus tripStatusToBadge(TripStatus status) {
  switch (status) {
    case TripStatus.completed:
      return BadgeStatus.success;
    case TripStatus.inProgress:
      return BadgeStatus.info;
    case TripStatus.scheduled:
      return BadgeStatus.warning;
    case TripStatus.cancelled:
      return BadgeStatus.danger;
  }
}

IconData tripStatusIcon(TripStatus status) {
  switch (status) {
    case TripStatus.completed:
      return Icons.check_circle_rounded;
    case TripStatus.inProgress:
      return Icons.local_shipping_rounded;
    case TripStatus.scheduled:
      return Icons.schedule_rounded;
    case TripStatus.cancelled:
      return Icons.cancel_rounded;
  }
}

class TripHistoryPage extends StatefulWidget {
  const TripHistoryPage({super.key});

  @override
  State<TripHistoryPage> createState() => _TripHistoryPageState();
}

class _TripHistoryPageState extends State<TripHistoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<TripCubit>().loadTrips();
  }

  void _openFilterSheet(TripStatus? current) {
    final cubit = context.read<TripCubit>();
    TripStatus? selected = current;
    showAppBottomSheet(
      context: context,
      title: 'Filter Trips',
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
                  ...TripStatus.values.map((s) => FilterChipOption(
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trip History')),
      body: BlocBuilder<TripCubit, TripState>(
        builder: (context, state) {
          if (state is TripLoading) return const SkeletonCardList();
          if (state is TripError) {
            return ErrorStateWidget(
              message: state.message,
              onRetry: () => context.read<TripCubit>().loadTrips(),
            );
          }
          final loaded = state as TripLoaded;
          return Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.screenPadding),
            child: Column(
              children: [
                const SizedBox(height: 12),
                AppSearchBar(
                  hint: 'Search plate, driver or location',
                  onChanged: context.read<TripCubit>().search,
                  onFilterTap: () => _openFilterSheet(loaded.statusFilter),
                  showFilterDot: loaded.statusFilter != null,
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${loaded.visibleTrips.length} trip${loaded.visibleTrips.length == 1 ? '' : 's'}',
                    style: AppTextStyles.bodySmall,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: loaded.visibleTrips.isEmpty
                      ? const EmptyStateWidget(
                    icon: Icons.route_outlined,
                    title: 'No trips found',
                    message: 'Try adjusting your search or filters.',
                  )
                      : RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      await context
                          .read<TripCubit>()
                          .loadTrips(isRefresh: true);
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: loaded.visibleTrips.length,
                      separatorBuilder: (_, __) =>
                      const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        return _TripCard(trip: loaded.visibleTrips[index]);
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

class _TripCard extends StatelessWidget {
  final Trip trip;
  const _TripCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(tripStatusIcon(trip.status),
                    size: 16, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(trip.vehiclePlate,
                    style: AppTextStyles.h3.copyWith(fontSize: 15)),
              ),
              StatusBadge(
                  label: trip.status.label, status: tripStatusToBadge(trip.status)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trip.originAddress,
                        style: AppTextStyles.bodySmall,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.arrow_forward_rounded,
                    size: 14, color: AppColors.textTertiary),
              ),
              Expanded(
                child: Text(trip.destinationAddress,
                    style: AppTextStyles.bodySmall,
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.person_rounded, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text(trip.driverName, style: AppTextStyles.caption),
              const SizedBox(width: 14),
              Icon(Icons.route_rounded, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text('${trip.distanceKm} km', style: AppTextStyles.caption),
              const Spacer(),
              Text(DateFormatter.relative(trip.startTime),
                  style: AppTextStyles.caption),
            ],
          ),
        ],
      ),
    );
  }
}