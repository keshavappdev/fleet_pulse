import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../domain/entities/vehicle.dart';

/// A stylized, "live-looking" map simulation.
/// Draws a mock road grid, a route polyline, and an animated pulsing
/// marker for the vehicle's current position — all using CustomPaint,
/// no real map SDK / no real GPS.
class VehicleMapSimulation extends StatefulWidget {
  final Vehicle vehicle;
  const VehicleMapSimulation({super.key, required this.vehicle});

  @override
  State<VehicleMapSimulation> createState() => _VehicleMapSimulationState();
}

class _VehicleMapSimulationState extends State<VehicleMapSimulation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  late final AnimationController _driftController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulseController.dispose();
    _driftController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      child: Container(
        height: 240,
        width: double.infinity,
        color: const Color(0xFFEFF2F8),
        child: Stack(
          children: [
            CustomPaint(
              size: Size.infinite,
              painter: _RoadGridPainter(),
            ),
            AnimatedBuilder(
              animation: Listenable.merge([_pulseController, _driftController]),
              builder: (context, _) {
                return CustomPaint(
                  size: Size.infinite,
                  painter: _RoutePainter(
                    routeCount: widget.vehicle.routeHistory.length,
                    pulseValue: _pulseController.value,
                    driftValue: _driftController.value,
                  ),
                );
              },
            ),
            Positioned(
              left: 12,
              top: 12,
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(color: AppColors.shadow, blurRadius: 8)
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                          color: AppColors.success, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text('Live simulation',
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.textPrimary)),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 12,
              bottom: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on_rounded,
                        color: AppColors.primary, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        widget.vehicle.currentLocation.address,
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.textPrimary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${widget.vehicle.currentLocation.lat.toStringAsFixed(3)}, ${widget.vehicle.currentLocation.lng.toStringAsFixed(3)}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoadGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = const Color(0xFFD9DEEA)
      ..strokeWidth = 3;

    final minorPaint = Paint()
      ..color = const Color(0xFFE3E7F0)
      ..strokeWidth = 1.2;

    // Minor grid
    for (double x = 0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), minorPaint);
    }
    for (double y = 0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), minorPaint);
    }

    // Major "roads"
    canvas.drawLine(Offset(size.width * 0.2, 0),
        Offset(size.width * 0.2, size.height), roadPaint);
    canvas.drawLine(Offset(size.width * 0.65, 0),
        Offset(size.width * 0.65, size.height), roadPaint);
    canvas.drawLine(Offset(0, size.height * 0.3),
        Offset(size.width, size.height * 0.3), roadPaint);
    canvas.drawLine(Offset(0, size.height * 0.75),
        Offset(size.width, size.height * 0.75), roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoutePainter extends CustomPainter {
  final int routeCount;
  final double pulseValue;
  final double driftValue;

  _RoutePainter({
    required this.routeCount,
    required this.pulseValue,
    required this.driftValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(7);
    final points = <Offset>[];
    double x = size.width * 0.15;
    double y = size.height * 0.85;
    points.add(Offset(x, y));

    for (int i = 0; i < routeCount; i++) {
      x += (size.width * 0.6 / routeCount) + rnd.nextDouble() * 10 - 5;
      y -= (size.height * 0.55 / routeCount) + rnd.nextDouble() * 8 - 4;
      points.add(Offset(x.clamp(10, size.width - 10), y.clamp(10, size.height - 10)));
    }

    final routePaint = Paint()
      ..color = AppColors.primary.withOpacity(0.85)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, routePaint);

    // Start marker
    final startPaint = Paint()..color = AppColors.textTertiary;
    canvas.drawCircle(points.first, 5, startPaint);

    // Current position = last point, drifting slightly to feel "live"
    final current = Offset(
      points.last.dx + sin(driftValue * pi * 2) * 4,
      points.last.dy + cos(driftValue * pi * 2) * 4,
    );

    // Pulsing halo
    final haloPaint = Paint()
      ..color = AppColors.primary.withOpacity((1 - pulseValue) * 0.4);
    canvas.drawCircle(current, 10 + pulseValue * 14, haloPaint);

    // Vehicle marker
    final markerPaint = Paint()..color = AppColors.primary;
    canvas.drawCircle(current, 8, Paint()..color = Colors.white);
    canvas.drawCircle(current, 7, markerPaint);
    canvas.drawCircle(current, 2.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) => true;
}