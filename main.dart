import 'package:flutter/material.dart';
import 'injection_container.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const FleetPulseApp());
}