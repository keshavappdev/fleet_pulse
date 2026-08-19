import 'dart:math';

/// Utility for generating realistic-looking mock IDs, reference numbers,
/// and codes used across FleetPulse's local mock data sources.
/// Kept deterministic-friendly (accepts an optional Random seed) so
/// generated datasets stay stable across hot reloads within a session.
class MockIdGenerator {
  MockIdGenerator._();

  static final Random _random = Random();

  /// Generates a prefixed sequential-looking ID, e.g. "veh_7", "trip_23".
  static String withPrefix(String prefix, int index) => '${prefix}_$index';

  /// Generates a random alphanumeric ID of [length] characters,
  /// e.g. "A3F9K2".
  static String randomCode({int length = 6, Random? random}) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rnd = random ?? _random;
    return List.generate(
      length,
          (_) => chars[rnd.nextInt(chars.length)],
    ).join();
  }

  /// Generates a mock vehicle plate number, e.g. "FL-4821".
  static String vehiclePlate({Random? random}) {
    final rnd = random ?? _random;
    final number = 1000 + rnd.nextInt(9000);
    return 'FL-$number';
  }

  /// Generates a mock driver license number, e.g. "DL-9241".
  static String licenseNumber({Random? random}) {
    final rnd = random ?? _random;
    final number = 1000 + rnd.nextInt(9000);
    return 'DL-$number';
  }

  /// Generates a mock trip reference number, e.g. "TRP-2026-0842".
  static String tripReference({int? year, Random? random}) {
    final rnd = random ?? _random;
    final y = year ?? DateTime.now().year;
    final number = 100 + rnd.nextInt(9899);
    return 'TRP-$y-${number.toString().padLeft(4, '0')}';
  }

  /// Generates a mock invoice/receipt number, e.g. "INV-58231".
  static String invoiceNumber({Random? random}) {
    final rnd = random ?? _random;
    final number = 10000 + rnd.nextInt(89999);
    return 'INV-$number';
  }

  /// Generates a simple incrementing UUID-like string for cases where
  /// a unique-looking ID is needed without any particular format,
  /// e.g. "id_3f8a1c92".
  static String uuidLike({Random? random}) {
    final rnd = random ?? _random;
    return 'id_${randomCode(length: 8, random: rnd).toLowerCase()}';
  }
}