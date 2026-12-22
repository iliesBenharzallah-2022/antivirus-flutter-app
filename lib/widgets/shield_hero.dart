import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum ShieldVisualState {
  protected,
  scanning,
  warning,
  threat,
}

class ShieldHero extends StatefulWidget {
  const ShieldHero({
    super.key,
    required this.state,
    required this.headline,
    required this.subtitle,
    required this.primaryActionLabel,
    required this.onPrimaryAction,
    this.badgeText,
  });

  final ShieldVisualState state;
  final String headline;
  final String subtitle;
  final String primaryActionLabel;
  final VoidCallback onPrimaryAction;
  final String? badgeText;

  @override
  State<ShieldHero> createState() => _ShieldHeroState();
}

class _ShieldHeroState extends State<ShieldHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _accent => switch (widget.state) {
    ShieldVisualState.protected => ShieldColors.safe,
    ShieldVisualState.scanning => ShieldColors.primaryDark,
    ShieldVisualState.warning => ShieldColors.warning,
    ShieldVisualState.threat => ShieldColors.danger,
  };

  IconData get _icon => switch (widget.state) {
    ShieldVisualState.protected => Icons.verified_user_rounded,
    ShieldVisualState.scanning => Icons.radar_rounded,
    ShieldVisualState.warning => Icons.shield_outlined,
    ShieldVisualState.threat => Icons.gpp_bad_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final accent = _accent;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: isDark
              ? [
                  accent.withValues(alpha: 0.18),
                  ShieldColors.darkSurface,
                  ShieldColors.darkSurface,
                ]
              : [
                  accent.withValues(alpha: 0.14),
                  Colors.white,
                  Colors.white,
                ],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.38)),
      ),
      child: Column(
        children: [
          if (widget.badgeText != null) ...[
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  widget.badgeText!,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: 132,
            height: 132,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: _PulseRingPainter(
                    progress: _controller.value,
                    color: accent,
                    spinning: widget.state == ShieldVisualState.scanning,
                  ),
                  child: Center(child: child),
                );
              },
              child: Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: 0.16),
                  border: Border.all(color: accent.withValues(alpha: 0.65), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.25),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(_icon, size: 40, color: accent),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            widget.headline,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: widget.onPrimaryAction,
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: Icon(
                widget.state == ShieldVisualState.scanning
                    ? Icons.visibility_rounded
                    : Icons.play_arrow_rounded,
              ),
              label: Text(
                widget.primaryActionLabel,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseRingPainter extends CustomPainter {
  _PulseRingPainter({
    required this.progress,
    required this.color,
    required this.spinning,
  });

  final double progress;
  final Color color;
  final bool spinning;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    for (var i = 0; i < 2; i++) {
      final p = (progress + i * 0.5) % 1.0;
      final radius = 38 + (maxRadius - 38) * p;
      final alpha = (1.0 - p) * 0.35;
      final paint = Paint()
        ..color = color.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(center, radius, paint);
    }

    if (spinning) {
      final arcPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3.5;
      final rect = Rect.fromCircle(center: center, radius: maxRadius - 12);
      canvas.drawArc(
        rect,
        progress * 2 * math.pi,
        math.pi * 0.75,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PulseRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.spinning != spinning;
}
