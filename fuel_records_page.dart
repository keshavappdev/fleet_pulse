import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/fuel_record.dart';
import '../cubit/fuel_cubit.dart';

class FuelRecordsPage extends StatefulWidget {
  const FuelRecordsPage({super.key});

  @override
  State<FuelRecordsPage> createState() => _FuelRecordsPageState();
}

class _FuelRecordsPageState extends State<FuelRecordsPage> {
  @override
  void initState() {
    super.initState();
    context.read<FuelCubit>().loadRecords();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fuel Records')),
      body: BlocBuilder<FuelCubit, FuelState>(
        builder: (context, state) {
          if (state is FuelLoading) return const SkeletonCardList();
          if (state is FuelError) {
            return ErrorStateWidget(
              message: state.message,
              onRetry: () => context.read<FuelCubit>().loadRecords(),
            );
          }
          final loaded = state as FuelLoaded;
          return Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.screenPadding),
            child: Column(
              children: [
                const SizedBox(height: 12),
                _SummaryBar(totalCost: loaded.totalCost, totalLiters: loaded.totalLiters),
                const SizedBox(height: 12),
                AppSearchBar(
                  hint: 'Search plate or station',
                  onChanged: context.read<FuelCubit>().search,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: loaded.records.isEmpty
                      ? const EmptyStateWidget(
                    icon: Icons.local_gas_station_outlined,
                    title: 'No fuel records',
                    message: 'No records match your search.',
                  )
                      : RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      await context
                          .read<FuelCubit>()
                          .loadRecords(isRefresh: true);
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: loaded.records.length,
                      separatorBuilder: (_, __) =>
                      const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        return _FuelCard(record: loaded.records[index]);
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

class _SummaryBar extends StatelessWidget {
  final double totalCost;
  final double totalLiters;
  const _SummaryBar({required this.totalCost, required this.totalLiters});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _chip(
            icon: Icons.attach_money_rounded,
            label: 'Total Spent',
            value: '\$${totalCost.toStringAsFixed(0)}',
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _chip(
            icon: Icons.local_gas_station_rounded,
            label: 'Total Fuel',
            value: '${totalLiters.toStringAsFixed(0)} L',
            color: AppColors.success,
          ),
        ),
      ],
    );
  }

  Widget _chip(
      {required IconData icon,
        required String label,
        required String value,
        required Color color}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration:
            BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
                Text(label, style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FuelCard extends StatelessWidget {
  final FuelRecord record;
  const _FuelCard({required this.record});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.successBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.local_gas_station_rounded,
                color: AppColors.success),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(record.vehiclePlate, style: AppTextStyles.h3.copyWith(fontSize: 15)),
                    const SizedBox(width: 8),
                    if (record.isFullTank)
                      Container(
                        padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.infoBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text('FULL',
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.info, fontWeight: FontWeight.w700)),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(record.stationName, style: AppTextStyles.bodySmall),
                const SizedBox(height: 4),
                Text(DateFormatter.shortDate(record.date), style: AppTextStyles.caption),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('\$${record.totalCost.toStringAsFixed(2)}',
                  style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text('${record.liters} L', style: AppTextStyles.caption),
            ],
          ),
        ],
      ),
    );
  }
}