import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/security_models.dart';
import '../theme/app_theme.dart';

class RadarScanner extends StatefulWidget {
  const RadarScanner({
    super.key,
    required this.progress,
    required this.status,
    required this.threatsFound,
  });

  final double progress;
  final ScanStatus status;
  final int threatsFound;

  @override
  State<RadarScanner> createState() => _RadarScannerState();
}

class _RadarScannerState extends State<RadarScanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    if (widget.status == ScanStatus.running) {
      _spinController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant RadarScanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status == ScanStatus.running && !_spinController.isAnimating) {
      _spinController.repeat();
    } else if (widget.status != ScanStatus.running && _spinController.isAnimating) {
      _spinController.stop();
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  Color get _activeColor {
    if (widget.threatsFound > 0 && widget.status == ScanStatus.completed) {
      return ShieldColors.danger;
    }
    if (widget.status == ScanStatus.completed) return ShieldColors.safe;
    if (widget.status == ScanStatus.paused) return ShieldColors.warning;
    if (widget.status == ScanStatus.cancelled) return ShieldColors.warning;
    return ShieldColors.primaryDark;
  }

  @override
  Widget build(BuildContext context) {
    final color = _activeColor;
    final pct = (widget.progress * 100).round();
    final theme = Theme.of(context);

    return SizedBox(
      width: 210,
      height: 210,
      child: AnimatedBuilder(
        animation: _spinController,
        builder: (context, child) {
          return CustomPaint(
            painter: _RadarPainter(
              progress: widget.progress,
              sweepAngle: _spinController.value * 2 * math.pi,
              color: color,
              isRunning: widget.status == ScanStatus.running,
              trackColor: theme.colorScheme.outline.withValues(alpha: 0.45),
            ),
            child: child,
          );
        },
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.status == ScanStatus.completed
                    ? (widget.threatsFound > 0
                        ? Icons.warning_amber_rounded
                        : Icons.check_circle_rounded)
                    : Icons.shield_rounded,
                size: 32,
                color: color,
              ),
              const SizedBox(height: 6),
              Text(
                widget.status == ScanStatus.idle ? 'جاهز' : '$pct%',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Text(
                switch (widget.status) {
                  ScanStatus.idle => 'اختر نوع الفحص',
                  ScanStatus.running => 'جاري التحليل',
                  ScanStatus.paused => 'متوقف مؤقتاً',
                  ScanStatus.completed =>
                    widget.threatsFound > 0 ? 'توجد تهديدات' : 'نظيف وآمن',
                  ScanStatus.cancelled => 'تم الإلغاء',
                },
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.progress,
    required this.sweepAngle,
    required this.color,
    required this.isRunning,
    required this.trackColor,
  });

  final double progress;
  final double sweepAngle;
  final Color color;
  final bool isRunning;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 10;

    // Subtle concentric radar grid rings
    final gridPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, outerRadius * 0.45, gridPaint);
    canvas.drawCircle(center, outerRadius * 0.72, gridPaint);

    // Track ring
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    canvas.drawCircle(center, outerRadius, trackPaint);

    // Progress arc
    if (progress > 0) {
      final progressPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 10;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: outerRadius),
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        progressPaint,
      );
    }

    // Sweeping radar beam when scanning
    if (isRunning) {
      final rect = Rect.fromCircle(center: center, radius: outerRadius - 6);
      final sweepPaint = Paint()
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: math.pi / 2,
          colors: [
            color.withValues(alpha: 0.0),
            color.withValues(alpha: 0.24),
          ],
          transform: GradientRotation(sweepAngle - math.pi / 2),
        ).createShader(rect);
      canvas.drawArc(rect, sweepAngle - math.pi / 2, math.pi / 2, true, sweepPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.sweepAngle != sweepAngle ||
      oldDelegate.color != color ||
      oldDelegate.isRunning != isRunning;
}
