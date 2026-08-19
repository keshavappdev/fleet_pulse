import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/filter_bottom_sheet.dart';
import '../../domain/entities/vehicle.dart';
import '../cubit/vehicle_list_cubit.dart';

class VehicleFilterSheetContent extends StatefulWidget {
  final VehicleFilter initialFilter;
  final ValueChanged<VehicleFilter> onApply;

  const VehicleFilterSheetContent({
    super.key,
    required this.initialFilter,
    required this.onApply,
  });

  @override
  State<VehicleFilterSheetContent> createState() =>
      _VehicleFilterSheetContentState();
}

class _VehicleFilterSheetContentState
    extends State<VehicleFilterSheetContent> {
  late Set<VehicleStatus> _statuses;
  late Set<String> _types;
  late VehicleSortOption _sort;

  static const _typeOptions = ['Truck', 'Van', 'Pickup', 'SUV'];

  @override
  void initState() {
    super.initState();
    _statuses = {...widget.initialFilter.statuses};
    _types = {...widget.initialFilter.types};
    _sort = widget.initialFilter.sortOption;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Status', style: AppTextStyles.subtitle),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: VehicleStatus.values.map((s) {
            final selected = _statuses.contains(s);
            return FilterChipOption(
              label: s.label,
              selected: selected,
              onTap: () => setState(() {
                selected ? _statuses.remove(s) : _statuses.add(s);
              }),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        Text('Vehicle Type', style: AppTextStyles.subtitle),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _typeOptions.map((t) {
            final selected = _types.contains(t);
            return FilterChipOption(
              label: t,
              selected: selected,
              onTap: () => setState(() {
                selected ? _types.remove(t) : _types.add(t);
              }),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        Text('Sort By', style: AppTextStyles.subtitle),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: {
            VehicleSortOption.plateAsc: 'Plate Number',
            VehicleSortOption.mileageDesc: 'Highest Mileage',
            VehicleSortOption.fuelAsc: 'Lowest Fuel',
            VehicleSortOption.statusPriority: 'Needs Attention',
          }.entries.map((e) {
            return FilterChipOption(
              label: e.value,
              selected: _sort == e.key,
              onTap: () => setState(() => _sort = e.key),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _statuses.clear();
                    _types.clear();
                    _sort = VehicleSortOption.plateAsc;
                  });
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Reset'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  widget.onApply(VehicleFilter(
                    statuses: _statuses,
                    types: _types,
                    sortOption: _sort,
                  ));
                  Navigator.pop(context);
                },
                child: const Text('Apply Filters'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}