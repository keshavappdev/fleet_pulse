import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/alert.dart';
import '../../domain/alert_repository.dart';

abstract class AlertsState extends Equatable {
  const AlertsState();
  @override
  List<Object?> get props => [];
}

class AlertsLoading extends AlertsState {}

class AlertsLoaded extends AlertsState {
  final List<AppAlert> alerts;
  final AlertSeverity? severityFilter;

  const AlertsLoaded({required this.alerts, this.severityFilter});

  int get unreadCount => alerts.where((a) => !a.isRead).length;

  @override
  List<Object?> get props => [alerts, severityFilter];
}

class AlertsError extends AlertsState {
  final String message;
  const AlertsError(this.message);
  @override
  List<Object?> get props => [message];
}

class AlertsCubit extends Cubit<AlertsState> {
  final AlertRepository repository;
  AlertsCubit(this.repository) : super(AlertsLoading());

  List<AppAlert> _cache = [];
  AlertSeverity? _severityFilter;

  Future<void> loadAlerts({bool isRefresh = false}) async {
    if (!isRefresh) emit(AlertsLoading());
    try {
      _cache = await repository.getAlerts();
      _apply();
    } catch (_) {
      emit(const AlertsError('Failed to load alerts. Please try again.'));
    }
  }

  void filterBySeverity(AlertSeverity? severity) {
    _severityFilter = severity;
    _apply();
  }

  void markAsRead(String id) {
    _cache = _cache
        .map((a) => a.id == id ? a.copyWith(isRead: true) : a)
        .toList();
    _apply();
  }

  void markAllAsRead() {
    _cache = _cache.map((a) => a.copyWith(isRead: true)).toList();
    _apply();
  }

  void dismiss(String id) {
    _cache = _cache.where((a) => a.id != id).toList();
    _apply();
  }

  void _apply() {
    var result = List<AppAlert>.from(_cache);
    if (_severityFilter != null) {
      result = result.where((a) => a.severity == _severityFilter).toList();
    }
    emit(AlertsLoaded(alerts: result, severityFilter: _severityFilter));
  }
}