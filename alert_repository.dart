import 'entities/alert.dart';

abstract class AlertRepository {
  Future<List<AppAlert>> getAlerts();
}