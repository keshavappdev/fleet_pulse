import '../domain/entities/alert.dart';
import '../domain/alert_repository.dart';
import 'datasources/alert_mock_datasource.dart';

class AlertRepositoryImpl implements AlertRepository {
  final AlertMockDataSource dataSource;
  AlertRepositoryImpl(this.dataSource);

  @override
  Future<List<AppAlert>> getAlerts() => dataSource.fetchAlerts();
}