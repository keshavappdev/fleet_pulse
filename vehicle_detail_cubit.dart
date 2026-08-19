import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/vehicle_repository.dart';

abstract class VehicleDetailState extends Equatable {
  const VehicleDetailState();
  @override
  List<Object?> get props => [];
}

class VehicleDetailLoading extends VehicleDetailState {}

class VehicleDetailLoaded extends VehicleDetailState {
  final Vehicle vehicle;
  const VehicleDetailLoaded(this.vehicle);
  @override
  List<Object?> get props => [vehicle];
}

class VehicleDetailError extends VehicleDetailState {
  final String message;
  const VehicleDetailError(this.message);
  @override
  List<Object?> get props => [message];
}

class VehicleDetailCubit extends Cubit<VehicleDetailState> {
  final VehicleRepository repository;

  VehicleDetailCubit(this.repository) : super(VehicleDetailLoading());

  Future<void> loadVehicle(String id) async {
    emit(VehicleDetailLoading());
    try {
      final vehicle = await repository.getVehicleById(id);
      emit(VehicleDetailLoaded(vehicle));
    } catch (e) {
      emit(const VehicleDetailError('Vehicle not found.'));
    }
  }
}