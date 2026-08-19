import '../domain/entities/trip.dart';
import '../domain/trip_repository.dart';
import 'datasources/trip_mock_datasource.dart';

class TripRepositoryImpl implements TripRepository {
  final TripMockDataSource dataSource;
  TripRepositoryImpl(this.dataSource);

  @override
  Future<List<Trip>> getTrips() => dataSource.fetchTrips();

  @override
  Future<List<Trip>> getTripsForVehicle(String vehicleId) =>
      dataSource.fetchTripsForVehicle(vehicleId);
}