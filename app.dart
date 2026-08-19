import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/navigation/main_shell.dart';

class FleetPulseApp extends StatelessWidget {
  const FleetPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FleetPulse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainShell(),
    );
  }
}