import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/driver.dart';
import '../../domain/driver_repository.dart';

abstract class DriverDetailState extends Equatable {
  const DriverDetailState();
  @override
  List<Object?> get props => [];
}

class DriverDetailLoading extends DriverDetailState {}

class DriverDetailLoaded extends DriverDetailState {
  final Driver driver;
  const DriverDetailLoaded(this.driver);
  @override
  List<Object?> get props => [driver];
}

class DriverDetailError extends DriverDetailState {
  final String message;
  const DriverDetailError(this.message);
  @override
  List<Object?> get props => [message];
}

class DriverDetailCubit extends Cubit<DriverDetailState> {
  final DriverRepository repository;
  DriverDetailCubit(this.repository) : super(DriverDetailLoading());

  Future<void> loadDriver(String id) async {
    emit(DriverDetailLoading());
    try {
      final driver = await repository.getDriverById(id);
      emit(DriverDetailLoaded(driver));
    } catch (_) {
      emit(const DriverDetailError('Driver not found.'));
    }
  }
}