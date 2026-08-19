import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/trip.dart';
import '../../domain/trip_repository.dart';

abstract class TripState extends Equatable {
  const TripState();
  @override
  List<Object?> get props => [];
}

class TripLoading extends TripState {}

class TripLoaded extends TripState {
  final List<Trip> allTrips;
  final List<Trip> visibleTrips;
  final String query;
  final TripStatus? statusFilter;

  const TripLoaded({
    required this.allTrips,
    required this.visibleTrips,
    required this.query,
    this.statusFilter,
  });

  @override
  List<Object?> get props => [allTrips, visibleTrips, query, statusFilter];
}

class TripError extends TripState {
  final String message;
  const TripError(this.message);
  @override
  List<Object?> get props => [message];
}

class TripCubit extends Cubit<TripState> {
  final TripRepository repository;
  TripCubit(this.repository) : super(TripLoading());

  List<Trip> _cache = [];
  String _query = '';
  TripStatus? _statusFilter;

  Future<void> loadTrips({bool isRefresh = false}) async {
    if (!isRefresh) emit(TripLoading());
    try {
      _cache = await repository.getTrips();
      _apply();
    } catch (_) {
      emit(const TripError('Failed to load trip history. Please try again.'));
    }
  }

  void search(String query) {
    _query = query;
    _apply();
  }

  void filterByStatus(TripStatus? status) {
    _statusFilter = status;
    _apply();
  }

  void _apply() {
    var result = List<Trip>.from(_cache);
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      result = result.where((t) {
        return t.vehiclePlate.toLowerCase().contains(q) ||
            t.driverName.toLowerCase().contains(q) ||
            t.originAddress.toLowerCase().contains(q) ||
            t.destinationAddress.toLowerCase().contains(q);
      }).toList();
    }
    if (_statusFilter != null) {
      result = result.where((t) => t.status == _statusFilter).toList();
    }
    emit(TripLoaded(
      allTrips: _cache,
      visibleTrips: result,
      query: _query,
      statusFilter: _statusFilter,
    ));
  }
}