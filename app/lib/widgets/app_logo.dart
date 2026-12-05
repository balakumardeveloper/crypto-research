import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// App logo: gradient rounded square with a rising chart line.
/// [progress] (0..1) controls how much of the line is drawn, so the splash
/// screen can animate it. Use the default (1.0) for a static logo.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96, this.progress = 1.0});

  final double size;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4F8CFF), Color(0xFF7B5CFF)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppPalette.accent.withAlpha(90),
            blurRadius: size * 0.35,
            spreadRadius: 1,
          ),
        ],
      ),
      child: CustomPaint(painter: _LogoLinePainter(progress)),
    );
  }
}

class _LogoLinePainter extends CustomPainter {
  _LogoLinePainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.22, h * 0.66)
      ..lineTo(w * 0.40, h * 0.48)
      ..lineTo(w * 0.54, h * 0.60)
      ..lineTo(w * 0.78, h * 0.30);

    final metric = path.computeMetrics().first;
    final p = progress.clamp(0.0, 1.0).toDouble();
    final length = metric.length * p;
    if (length <= 0) return;

    canvas.drawPath(
      metric.extractPath(0, length),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.075
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // glowing dot at the tip of the line
    final tip = metric.getTangentForOffset(length);
    if (tip != null) {
      canvas.drawCircle(tip.position, w * 0.065, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _LogoLinePainter old) => old.progress != progress;
}
