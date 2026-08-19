import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/fuel_record.dart';
import '../../domain/fuel_repository.dart';

abstract class FuelState extends Equatable {
  const FuelState();
  @override
  List<Object?> get props => [];
}

class FuelLoading extends FuelState {}

class FuelLoaded extends FuelState {
  final List<FuelRecord> records;
  final double totalCost;
  final double totalLiters;
  final String query;

  const FuelLoaded({
    required this.records,
    required this.totalCost,
    required this.totalLiters,
    required this.query,
  });

  @override
  List<Object?> get props => [records, totalCost, totalLiters, query];
}

class FuelError extends FuelState {
  final String message;
  const FuelError(this.message);
  @override
  List<Object?> get props => [message];
}

class FuelCubit extends Cubit<FuelState> {
  final FuelRepository repository;
  FuelCubit(this.repository) : super(FuelLoading());

  List<FuelRecord> _cache = [];
  String _query = '';

  Future<void> loadRecords({bool isRefresh = false}) async {
    if (!isRefresh) emit(FuelLoading());
    try {
      _cache = await repository.getFuelRecords();
      _apply();
    } catch (_) {
      emit(const FuelError('Failed to load fuel records. Please try again.'));
    }
  }

  void search(String query) {
    _query = query;
    _apply();
  }

  void _apply() {
    var result = List<FuelRecord>.from(_cache);
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      result = result
          .where((r) =>
      r.vehiclePlate.toLowerCase().contains(q) ||
          r.stationName.toLowerCase().contains(q))
          .toList();
    }
    final totalCost = result.fold<double>(0, (sum, r) => sum + r.totalCost);
    final totalLiters = result.fold<double>(0, (sum, r) => sum + r.liters);
    emit(FuelLoaded(
      records: result,
      totalCost: totalCost,
      totalLiters: totalLiters,
      query: _query,
    ));
  }
}