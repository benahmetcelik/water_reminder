import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:water_reminder/l10n/app_strings.dart';
import 'package:water_reminder/theme/app_theme.dart';

class CelebrationOverlay extends StatefulWidget {
  final VoidCallback onDismiss;

  const CelebrationOverlay({super.key, required this.onDismiss});

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _confettiController;
  late List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    _particles = List.generate(60, (_) => _Particle.random());
    _fadeController.forward();
    _confettiController.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) widget.onDismiss();
      });
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: Listenable.merge([_fadeController, _confettiController]),
        builder: (context, _) {
          return Stack(
            fit: StackFit.expand,
            children: [
              Opacity(
                opacity: 0.4 * _fadeController.value,
                child: Container(color: Colors.black),
              ),
              CustomPaint(
                painter: _ConfettiPainter(
                  progress: _confettiController.value,
                  particles: _particles,
                ),
                size: Size.infinite,
              ),
              Center(
                child: Opacity(
                  opacity: _fadeController.value,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.strings.celebrationTitle,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primary,
                              shadows: [
                                Shadow(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  blurRadius: 12,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.strings.celebrationSubtitle,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      const SizedBox(height: 24),
                      Icon(
                        Icons.celebration,
                        size: 64,
                        color: AppTheme.waterAccent,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Particle {
  final double x;
  final double y;
  final double vx;
  final double vy;
  final double size;
  final Color color;
  final double rotationSpeed;

  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.rotationSpeed,
  });

  factory _Particle.random() {
    final r = math.Random();
    final angle = r.nextDouble() * 2 * math.pi;
    final speed = 0.2 + r.nextDouble() * 0.35;
    return _Particle(
      x: 0.5,
      y: 0.35,
      vx: math.cos(angle) * speed,
      vy: math.sin(angle) * speed - 0.1,
      size: 5 + r.nextDouble() * 10,
      color: [
        AppTheme.primary,
        AppTheme.waterAccent,
        Colors.amber,
        Colors.white,
        Colors.orange.shade300,
      ][r.nextInt(5)],
      rotationSpeed: (r.nextDouble() - 0.5) * 12,
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  final List<_Particle> particles;

  _ConfettiPainter({required this.progress, required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final t = progress;
      final x = size.width * p.x + p.vx * size.width * t;
      final y = size.height * p.y + p.vy * size.height * t;
      final rotation = p.rotationSpeed * t * math.pi;
      if (y < size.height + 20) {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(rotation);
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6),
          const Radius.circular(2),
        );
        canvas.drawRRect(rect, Paint()..color = p.color);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.progress != progress;
}
