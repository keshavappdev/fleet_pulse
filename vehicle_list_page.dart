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
import '../cubit/vehicle_list_cubit.dart';
import '../widgets/vehicle_card.dart';
import '../widgets/vehicle_filter_sheet.dart';
import 'vehicle_detail_page.dart';

class VehicleListPage extends StatefulWidget {
  const VehicleListPage({super.key});

  @override
  State<VehicleListPage> createState() => _VehicleListPageState();
}

class _VehicleListPageState extends State<VehicleListPage> {
  @override
  void initState() {
    super.initState();
    context.read<VehicleListCubit>().loadVehicles();
  }

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(milliseconds: 300));
    // ignore: use_build_context_synchronously
    context.read<VehicleListCubit>().loadVehicles(isRefresh: true);
    await Future.delayed(const Duration(milliseconds: 500));
  }

  void _openFilterSheet(VehicleFilter current) {
    final cubit = context.read<VehicleListCubit>();
    showAppBottomSheet(
      context: context,
      title: 'Filter & Sort Vehicles',
      child: VehicleFilterSheetContent(
        initialFilter: current,
        onApply: cubit.applyFilter,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicles'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Add Vehicle — coming soon')),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<VehicleListCubit, VehicleListState>(
        builder: (context, state) {
          if (state is VehicleListLoading) {
            return const SkeletonCardList();
          }
          if (state is VehicleListError) {
            return ErrorStateWidget(
              message: state.message,
              onRetry: () => context.read<VehicleListCubit>().loadVehicles(),
            );
          }
          final loaded = state as VehicleListLoaded;

          return Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.screenPadding),
            child: Column(
              children: [
                const SizedBox(height: 12),
                AppSearchBar(
                  hint: 'Search plate, model or driver',
                  onChanged: context.read<VehicleListCubit>().search,
                  onFilterTap: () => _openFilterSheet(loaded.filter),
                  showFilterDot: loaded.filter.isActive,
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${loaded.visibleVehicles.length} vehicle${loaded.visibleVehicles.length == 1 ? '' : 's'} found',
                    style: AppTextStyles.bodySmall,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: loaded.visibleVehicles.isEmpty
                      ? const EmptyStateWidget(
                    icon: Icons.local_shipping_outlined,
                    title: 'No vehicles found',
                    message:
                    'Try adjusting your search or filters to find what you\'re looking for.',
                  )
                      : RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: _onRefresh,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: loaded.visibleVehicles.length,
                      separatorBuilder: (_, __) =>
                      const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final vehicle = loaded.visibleVehicles[index];
                        return TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: Duration(
                              milliseconds: 250 + index * 30),
                          curve: Curves.easeOut,
                          builder: (context, value, child) {
                            return Opacity(
                              opacity: value,
                              child: Transform.translate(
                                offset: Offset(0, (1 - value) * 12),
                                child: child,
                              ),
                            );
                          },
                          child: VehicleCard(
                            vehicle: vehicle,
                            onTap: () {
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  transitionDuration:
                                  const Duration(milliseconds: 350),
                                  pageBuilder: (_, anim, __) =>
                                      FadeTransition(
                                        opacity: anim,
                                        child: SlideTransition(
                                          position: Tween<Offset>(
                                            begin: const Offset(0, 0.03),
                                            end: Offset.zero,
                                          ).animate(anim),
                                          child: VehicleDetailPage(
                                              vehicleId: vehicle.id),
                                        ),
                                      ),
                                ),
                              );
                            },
                          ),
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