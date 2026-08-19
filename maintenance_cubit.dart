import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/maintenance_record.dart';
import '../../domain/maintenance_repository.dart';

abstract class MaintenanceState extends Equatable {
  const MaintenanceState();
  @override
  List<Object?> get props => [];
}

class MaintenanceLoading extends MaintenanceState {}

class MaintenanceLoaded extends MaintenanceState {
  final List<MaintenanceRecord> records;
  final MaintenanceStatus? statusFilter;
  final String query;

  const MaintenanceLoaded({
    required this.records,
    this.statusFilter,
    required this.query,
  });

  @override
  List<Object?> get props => [records, statusFilter, query];
}

class MaintenanceError extends MaintenanceState {
  final String message;
  const MaintenanceError(this.message);
  @override
  List<Object?> get props => [message];
}

class MaintenanceCubit extends Cubit<MaintenanceState> {
  final MaintenanceRepository repository;
  MaintenanceCubit(this.repository) : super(MaintenanceLoading());

  List<MaintenanceRecord> _cache = [];
  MaintenanceStatus? _statusFilter;
  String _query = '';

  Future<void> loadRecords({bool isRefresh = false}) async {
    if (!isRefresh) emit(MaintenanceLoading());
    try {
      _cache = await repository.getMaintenanceRecords();
      _apply();
    } catch (_) {
      emit(const MaintenanceError(
          'Failed to load maintenance records. Please try again.'));
    }
  }

  void search(String query) {
    _query = query;
    _apply();
  }

  void filterByStatus(MaintenanceStatus? status) {
    _statusFilter = status;
    _apply();
  }

  void _apply() {
    var result = List<MaintenanceRecord>.from(_cache);
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      result = result
          .where((r) =>
      r.vehiclePlate.toLowerCase().contains(q) ||
          r.title.toLowerCase().contains(q))
          .toList();
    }
    if (_statusFilter != null) {
      result = result.where((r) => r.status == _statusFilter).toList();
    }
    emit(MaintenanceLoaded(
        records: result, statusFilter: _statusFilter, query: _query));
  }
}