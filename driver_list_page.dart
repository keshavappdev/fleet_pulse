import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/filter_bottom_sheet.dart';
import '../../domain/entities/driver.dart';
import '../cubit/driver_list_cubit.dart';
import '../widgets/driver_card.dart';
import 'driver_detail_page.dart';

class DriverListPage extends StatefulWidget {
  const DriverListPage({super.key});

  @override
  State<DriverListPage> createState() => _DriverListPageState();
}

class _DriverListPageState extends State<DriverListPage> {
  @override
  void initState() {
    super.initState();
    context.read<DriverListCubit>().loadDrivers();
  }

  void _openFilterSheet(DriverStatus? current) {
    final cubit = context.read<DriverListCubit>();
    DriverStatus? selected = current;
    showAppBottomSheet(
      context: context,
      title: 'Filter Drivers',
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
                  ...DriverStatus.values.map((s) => FilterChipOption(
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
      appBar: AppBar(title: const Text('Drivers')),
      body: BlocBuilder<DriverListCubit, DriverListState>(
        builder: (context, state) {
          if (state is DriverListLoading) return const SkeletonCardList();
          if (state is DriverListError) {
            return ErrorStateWidget(
              message: state.message,
              onRetry: () => context.read<DriverListCubit>().loadDrivers(),
            );
          }
          final loaded = state as DriverListLoaded;
          return Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.screenPadding),
            child: Column(
              children: [
                const SizedBox(height: 12),
                AppSearchBar(
                  hint: 'Search drivers or vehicle plate',
                  onChanged: context.read<DriverListCubit>().search,
                  onFilterTap: () => _openFilterSheet(loaded.statusFilter),
                  showFilterDot: loaded.statusFilter != null,
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${loaded.visibleDrivers.length} driver${loaded.visibleDrivers.length == 1 ? '' : 's'}',
                    style: AppTextStyles.bodySmall,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: loaded.visibleDrivers.isEmpty
                      ? const EmptyStateWidget(
                    icon: Icons.badge_outlined,
                    title: 'No drivers found',
                    message: 'Try a different search term or filter.',
                  )
                      : RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      await context
                          .read<DriverListCubit>()
                          .loadDrivers(isRefresh: true);
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: loaded.visibleDrivers.length,
                      separatorBuilder: (_, __) =>
                      const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final driver = loaded.visibleDrivers[index];
                        return DriverCard(
                          driver: driver,
                          onTap: () {
                            Navigator.of(context).push(
                              PageRouteBuilder(
                                transitionDuration:
                                const Duration(milliseconds: 300),
                                pageBuilder: (_, anim, __) =>
                                    FadeTransition(
                                      opacity: anim,
                                      child: DriverDetailPage(
                                          driverId: driver.id),
                                    ),
                              ),
                            );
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