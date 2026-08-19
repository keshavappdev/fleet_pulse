import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/vehicle_repository.dart';

enum VehicleSortOption { plateAsc, mileageDesc, fuelAsc, statusPriority }

class VehicleFilter extends Equatable {
  final Set<VehicleStatus> statuses;
  final Set<String> types;
  final VehicleSortOption sortOption;

  const VehicleFilter({
    this.statuses = const {},
    this.types = const {},
    this.sortOption = VehicleSortOption.plateAsc,
  });

  VehicleFilter copyWith({
    Set<VehicleStatus>? statuses,
    Set<String>? types,
    VehicleSortOption? sortOption,
  }) {
    return VehicleFilter(
      statuses: statuses ?? this.statuses,
      types: types ?? this.types,
      sortOption: sortOption ?? this.sortOption,
    );
  }

  bool get isActive => statuses.isNotEmpty || types.isNotEmpty;

  @override
  List<Object?> get props => [statuses, types, sortOption];
}

abstract class VehicleListState extends Equatable {
  const VehicleListState();
  @override
  List<Object?> get props => [];
}

class VehicleListLoading extends VehicleListState {}

class VehicleListLoaded extends VehicleListState {
  final List<Vehicle> allVehicles;
  final List<Vehicle> visibleVehicles;
  final String query;
  final VehicleFilter filter;

  const VehicleListLoaded({
    required this.allVehicles,
    required this.visibleVehicles,
    required this.query,
    required this.filter,
  });

  @override
  List<Object?> get props => [allVehicles, visibleVehicles, query, filter];
}

class VehicleListError extends VehicleListState {
  final String message;
  const VehicleListError(this.message);
  @override
  List<Object?> get props => [message];
}

class VehicleListCubit extends Cubit<VehicleListState> {
  final VehicleRepository repository;

  VehicleListCubit(this.repository) : super(VehicleListLoading());

  List<Vehicle> _cache = [];
  String _query = '';
  VehicleFilter _filter = const VehicleFilter();

  Future<void> loadVehicles({bool isRefresh = false}) async {
    if (!isRefresh) emit(VehicleListLoading());
    try {
      final vehicles = await repository.getVehicles();
      _cache = vehicles;
      _applyFiltersAndEmit();
    } catch (e) {
      emit(VehicleListError('Failed to load vehicles. Please try again.'));
    }
  }

  void search(String query) {
    _query = query;
    _applyFiltersAndEmit();
  }

  void applyFilter(VehicleFilter filter) {
    _filter = filter;
    _applyFiltersAndEmit();
  }

  void clearFilter() {
    _filter = const VehicleFilter();
    _applyFiltersAndEmit();
  }

  void _applyFiltersAndEmit() {
    var result = List<Vehicle>.from(_cache);

    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      result = result.where((v) {
        return v.plateNumber.toLowerCase().contains(q) ||
            v.model.toLowerCase().contains(q) ||
            v.make.toLowerCase().contains(q) ||
            (v.assignedDriverName?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    if (_filter.statuses.isNotEmpty) {
      result = result.where((v) => _filter.statuses.contains(v.status)).toList();
    }

    if (_filter.types.isNotEmpty) {
      result = result.where((v) => _filter.types.contains(v.type)).toList();
    }

    switch (_filter.sortOption) {
      case VehicleSortOption.plateAsc:
        result.sort((a, b) => a.plateNumber.compareTo(b.plateNumber));
        break;
      case VehicleSortOption.mileageDesc:
        result.sort((a, b) => b.mileage.compareTo(a.mileage));
        break;
      case VehicleSortOption.fuelAsc:
        result.sort((a, b) => a.fuelLevel.compareTo(b.fuelLevel));
        break;
      case VehicleSortOption.statusPriority:
        const priority = {
          VehicleStatus.maintenance: 0,
          VehicleStatus.active: 1,
          VehicleStatus.idle: 2,
          VehicleStatus.offline: 3,
        };
        result.sort(
                (a, b) => priority[a.status]!.compareTo(priority[b.status]!));
        break;
    }

    emit(VehicleListLoaded(
      allVehicles: _cache,
      visibleVehicles: result,
      query: _query,
      filter: _filter,
    ));
  }
}