import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/driver.dart';
import '../../domain/driver_repository.dart';

abstract class DriverListState extends Equatable {
  const DriverListState();
  @override
  List<Object?> get props => [];
}

class DriverListLoading extends DriverListState {}

class DriverListLoaded extends DriverListState {
  final List<Driver> allDrivers;
  final List<Driver> visibleDrivers;
  final String query;
  final DriverStatus? statusFilter;

  const DriverListLoaded({
    required this.allDrivers,
    required this.visibleDrivers,
    required this.query,
    this.statusFilter,
  });

  @override
  List<Object?> get props => [allDrivers, visibleDrivers, query, statusFilter];
}

class DriverListError extends DriverListState {
  final String message;
  const DriverListError(this.message);
  @override
  List<Object?> get props => [message];
}

class DriverListCubit extends Cubit<DriverListState> {
  final DriverRepository repository;
  DriverListCubit(this.repository) : super(DriverListLoading());

  List<Driver> _cache = [];
  String _query = '';
  DriverStatus? _statusFilter;

  Future<void> loadDrivers({bool isRefresh = false}) async {
    if (!isRefresh) emit(DriverListLoading());
    try {
      _cache = await repository.getDrivers();
      _apply();
    } catch (_) {
      emit(const DriverListError('Failed to load drivers. Please try again.'));
    }
  }

  void search(String query) {
    _query = query;
    _apply();
  }

  void filterByStatus(DriverStatus? status) {
    _statusFilter = status;
    _apply();
  }

  void _apply() {
    var result = List<Driver>.from(_cache);
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      result = result
          .where((d) =>
      d.name.toLowerCase().contains(q) ||
          (d.assignedVehiclePlate?.toLowerCase().contains(q) ?? false))
          .toList();
    }
    if (_statusFilter != null) {
      result = result.where((d) => d.status == _statusFilter).toList();
    }
    result.sort((a, b) => a.name.compareTo(b.name));
    emit(DriverListLoaded(
      allDrivers: _cache,
      visibleDrivers: result,
      query: _query,
      statusFilter: _statusFilter,
    ));
  }
}