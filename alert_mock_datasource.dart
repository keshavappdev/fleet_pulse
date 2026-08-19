import 'dart:math';
import '../models/alert_model.dart';
import '../../domain/entities/alert.dart';

class AlertMockDataSource {
  static final List<AlertModel> _alerts = _generate();

  Future<List<AlertModel>> fetchAlerts() async {
    await Future.delayed(const Duration(milliseconds: 450));
    return _alerts;
  }

  static List<AlertModel> _generate() {
    final rnd = Random(71);
    final now = DateTime.now();

    final templates = <(String, String, AlertSeverity, AlertCategory, String?)>[
      ('Service Overdue', 'FL-9012 is 8 days overdue for scheduled maintenance.', AlertSeverity.critical, AlertCategory.maintenance, 'FL-9012'),
      ('Low Fuel Level', 'FL-4470 fuel level has dropped below 15%.', AlertSeverity.warning, AlertCategory.fuel, 'FL-4470'),
      ('License Expiring', 'Driver Nadia Popescu\'s license expires in 12 days.', AlertSeverity.warning, AlertCategory.driver, null),
      ('Vehicle Offline', 'FL-5309 has not reported location in 6 hours.', AlertSeverity.critical, AlertCategory.vehicle, 'FL-5309'),
      ('Trip Delayed', 'Trip #2291 for FL-2091 is running 40 minutes behind schedule.', AlertSeverity.warning, AlertCategory.trip, 'FL-2091'),
      ('Maintenance Completed', 'Brake service completed for FL-6720 at FleetCare Central.', AlertSeverity.info, AlertCategory.maintenance, 'FL-6720'),
      ('New Driver Onboarded', 'Layla Haddad has completed onboarding and is now active.', AlertSeverity.info, AlertCategory.driver, null),
      ('Excessive Idling', 'FL-8845 idled for over 45 minutes at Depot 3.', AlertSeverity.warning, AlertCategory.vehicle, 'FL-8845'),
      ('Fuel Anomaly Detected', 'Unusual fuel consumption pattern detected on FL-3157.', AlertSeverity.critical, AlertCategory.fuel, 'FL-3157'),
      ('System Backup Complete', 'Nightly fleet data backup completed successfully.', AlertSeverity.info, AlertCategory.system, null),
      ('Speed Limit Exceeded', 'FL-1042 exceeded posted speed limit on NH-8.', AlertSeverity.warning, AlertCategory.trip, 'FL-1042'),
      ('Insurance Renewal Due', 'FL-7213 insurance policy renews in 20 days.', AlertSeverity.info, AlertCategory.vehicle, 'FL-7213'),
    ];

    return List.generate(templates.length, (i) {
      final t = templates[i];
      return AlertModel(
        id: 'alert_${i + 1}',
        title: t.$1,
        message: t.$2,
        severity: t.$3,
        category: t.$4,
        timestamp: now.subtract(Duration(
            hours: rnd.nextInt(72), minutes: rnd.nextInt(59))),
        isRead: rnd.nextBool() && i > 2,
        relatedVehiclePlate: t.$5,
      );
    })
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }
}