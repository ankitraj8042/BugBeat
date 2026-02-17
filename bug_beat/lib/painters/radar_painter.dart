import 'dart:math' as math;
import 'package:flutter/material.dart';

class RadarPainter extends CustomPainter {
  final double rotation; // 0.0 to 1.0
  final bool isActive;
  final List<PestBlip> pestBlips;

  RadarPainter({
    required this.rotation,
    required this.isActive,
    this.pestBlips = const [],
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw background circles (range rings)
    _drawRangeRings(canvas, center, radius);

    // Draw grid lines
    _drawGridLines(canvas, center, radius);

    // Draw rotating beam if active
    if (isActive) {
      _drawRadarBeam(canvas, center, radius);
    }

    // Draw pest blips
    for (var blip in pestBlips) {
      _drawPestBlip(canvas, center, radius, blip);
    }

    // Draw center circle
    _drawCenter(canvas, center);
  }

  void _drawRangeRings(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Draw 3 concentric circles
    for (int i = 1; i <= 3; i++) {
      final ringRadius = radius * i / 3;
      paint.color = const Color(0xFF6366F1).withOpacity(0.15);
      canvas.drawCircle(center, ringRadius, paint);
    }

    // Outer border
    paint.color = const Color(0xFF6366F1).withOpacity(0.3);
    paint.strokeWidth = 2;
    canvas.drawCircle(center, radius, paint);
  }

  void _drawGridLines(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..color = const Color(0xFF6366F1).withOpacity(0.1)
      ..strokeWidth = 1;

    // Draw cross lines
    // Vertical
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      paint,
    );
    // Horizontal
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      paint,
    );
  }

  void _drawRadarBeam(Canvas canvas, Offset center, double radius) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation * 2 * math.pi);

    // Draw sweeping beam with gradient
    final gradient = SweepGradient(
      startAngle: 0,
      endAngle: math.pi / 3, // 60-degree sweep
      colors: [
        const Color(0xFF6366F1).withOpacity(0.6),
        const Color(0xFF8B5CF6).withOpacity(0.4),
        const Color(0xFF6366F1).withOpacity(0.0),
      ],
    );

    final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.fill;

    canvas.drawArc(rect, 0, math.pi / 3, true, paint);

    // Draw beam line
    final linePaint = Paint()
      ..color = const Color(0xFF8B5CF6).withOpacity(0.8)
      ..strokeWidth = 2;
    canvas.drawLine(Offset.zero, Offset(radius, 0), linePaint);

    canvas.restore();
  }

  void _drawPestBlip(Canvas canvas, Offset center, double radius, PestBlip blip) {
    final blipPosition = Offset(
      center.dx + blip.distance * radius * math.cos(blip.angle),
      center.dy + blip.distance * radius * math.sin(blip.angle),
    );

    // Draw pulsing circle
    final paint = Paint()
      ..color = _getPestColor(blip.confidence).withOpacity(0.3)
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(blipPosition, 12 * blip.pulseScale, paint);

    // Draw solid center
    paint.color = _getPestColor(blip.confidence);
    canvas.drawCircle(blipPosition, 6, paint);

    // Draw border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(blipPosition, 6, borderPaint);
  }

  void _drawCenter(Canvas canvas, Offset center) {
    // Draw center circle
    final paint = Paint()
      ..color = const Color(0xFF6366F1).withOpacity(0.2)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 8, paint);

    // Draw center dot
    paint.color = const Color(0xFF8B5CF6);
    canvas.drawCircle(center, 4, paint);
  }

  Color _getPestColor(double confidence) {
    if (confidence > 0.7) {
      return const Color(0xFFEF4444); // Red for high confidence
    } else if (confidence > 0.4) {
      return const Color(0xFFF59E0B); // Orange for medium confidence
    } else {
      return const Color(0xFFFBBF24); // Yellow for low confidence
    }
  }

  @override
  bool shouldRepaint(RadarPainter oldDelegate) {
    return oldDelegate.rotation != rotation ||
        oldDelegate.isActive != isActive ||
        oldDelegate.pestBlips.length != pestBlips.length;
  }
}

class PestBlip {
  final double distance; // 0.0 to 1.0 (0 = center, 1 = edge)
  final double angle; // radians
  final double confidence; // 0.0 to 1.0
  final double pulseScale; // animation scale

  PestBlip({
    required this.distance,
    required this.angle,
    required this.confidence,
    this.pulseScale = 1.0,
  });
}
