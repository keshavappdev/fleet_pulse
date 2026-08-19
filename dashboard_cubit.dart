import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/dashboard_repository.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final DashboardRepository repository;
  DashboardCubit(this.repository) : super(DashboardLoading());

  Future<void> loadDashboard({bool isRefresh = false}) async {
    if (!isRefresh) emit(DashboardLoading());
    try {
      final summary = await repository.getDashboardSummary();
      emit(DashboardLoaded(summary));
    } catch (_) {
      emit(const DashboardError(
          'Failed to load dashboard data. Please try again.'));
    }
  }
}