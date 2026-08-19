import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../domain/entities/dashboard_summary.dart';

class MaintenanceCostChart extends StatefulWidget {
  final List<MaintenanceCostSlice> data;
  const MaintenanceCostChart({super.key, required this.data});

  @override
  State<MaintenanceCostChart> createState() => _MaintenanceCostChartState();
}

class _MaintenanceCostChartState extends State<MaintenanceCostChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final total = widget.data.fold<double>(0, (sum, d) => sum + d.cost);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 14, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.pie_chart_rounded, size: 18, color: AppColors.warning),
              const SizedBox(width: 8),
              Text('Maintenance Costs', style: AppTextStyles.h3),
            ],
          ),
          const SizedBox(height: 4),
          Text('Breakdown by category (this quarter)', style: AppTextStyles.bodySmall),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                height: 140,
                width: 140,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, animValue, _) {
                    return PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 38,
                        pieTouchData: PieTouchData(
                          touchCallback: (event, response) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  response == null ||
                                  response.touchedSection == null) {
                                _touchedIndex = -1;
                                return;
                              }
                              _touchedIndex =
                                  response.touchedSection!.touchedSectionIndex;
                            });
                          },
                        ),
                        sections: List.generate(widget.data.length, (i) {
                          final slice = widget.data[i];
                          final isTouched = i == _touchedIndex;
                          final pct = (slice.cost / total) * 100;
                          return PieChartSectionData(
                            value: slice.cost * animValue,
                            color: AppColors.chartPalette[i % AppColors.chartPalette.length],
                            radius: isTouched ? 30 : 24,
                            title: animValue > 0.9 ? '${pct.toStringAsFixed(0)}%' : '',
                            titleStyle: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white),
                          );
                        }),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(widget.data.length, (i) {
                    final slice = widget.data[i];
                    final color = AppColors.chartPalette[i % AppColors.chartPalette.length];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration:
                            BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(slice.category,
                                style: AppTextStyles.bodySmall,
                                overflow: TextOverflow.ellipsis),
                          ),
                          Text('\$${slice.cost.toStringAsFixed(0)}',
                              style: AppTextStyles.caption
                                  .copyWith(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}