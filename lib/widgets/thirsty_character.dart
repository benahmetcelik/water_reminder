import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:water_reminder/theme/app_theme.dart';

class ThirstyCharacter extends StatefulWidget {
  final double size;
  /// 0.0 = boş, 1.0 = hedefe ulaşıldı (tam dolu)
  final double waterLevel;

  const ThirstyCharacter({super.key, this.size = 120, this.waterLevel = 0.0});

  @override
  State<ThirstyCharacter> createState() => _ThirstyCharacterState();
}

class _ThirstyCharacterState extends State<ThirstyCharacter>
    with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _waveController;
  double _animatedLevel = 0.0;

  @override
  void initState() {
    super.initState();
    _animatedLevel = widget.waterLevel.clamp(0.0, 1.0);
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
  }

  @override
  void didUpdateWidget(ThirstyCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.waterLevel != widget.waterLevel) {
      _animatedLevel = widget.waterLevel.clamp(0.0, 1.0);
    }
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final targetLevel = widget.waterLevel.clamp(0.0, 1.0);
    return AnimatedBuilder(
      animation: Listenable.merge([_bounceController, _waveController]),
      builder: (context, child) {
        final bounce = 4 * math.sin(_bounceController.value * math.pi);
        return Transform.translate(
          offset: Offset(0, bounce),
          child: child,
        );
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: _animatedLevel, end: targetLevel),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutCubic,
        onEnd: () => setState(() => _animatedLevel = targetLevel),
        builder: (context, animatedLevel, _) {
          return SizedBox(
            width: s,
            height: s,
            child: CustomPaint(
              painter: _ThirstyCharacterPainter(
                waterLevel: animatedLevel,
                waveValue: _waveController.value,
              ),
              size: Size(s, s),
            ),
          );
        },
      ),
    );
  }
}

class _ThirstyCharacterPainter extends CustomPainter {
  final double waterLevel;
  final double waveValue;

  _ThirstyCharacterPainter({required this.waterLevel, this.waveValue = 0.0});

  Path _bodyPath(Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final path = Path();
    path.moveTo(cx, cy + h * 0.2);
    path.quadraticBezierTo(
      cx + w * 0.4, cy + h * 0.15,
      cx + w * 0.25, cy - h * 0.1,
    );
    path.quadraticBezierTo(cx, cy - h * 0.35, cx - w * 0.25, cy - h * 0.1);
    path.quadraticBezierTo(
      cx - w * 0.4, cy + h * 0.15,
      cx, cy + h * 0.2,
    );
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final bodyPath = _bodyPath(size);

    // Cam gövde: ince çerçeve + çok hafif dolgu (cam hissi)
    final glassFillPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
    canvas.drawPath(bodyPath, glassFillPaint);

    final glassStrokePaint = Paint()
      ..color = AppTheme.primary.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawPath(bodyPath, glassStrokePaint);

    // İçinde su: body path ile kırpıp alttan su seviyesine kadar doldur
    final bodyBottomY = cy + h * 0.2;
    final bodyTopY = cy - h * 0.35;
    final bodyHeight = bodyBottomY - bodyTopY;
    final waterSurfaceY = bodyBottomY - (waterLevel * bodyHeight);

    canvas.save();
    canvas.clipPath(bodyPath);

    // Su dolgusu (gradient: üstte daha açık, altta daha koyu)
    final waterRect = Rect.fromLTRB(0, waterSurfaceY, w, h + 10);
    final waterGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        AppTheme.waterAccent.withValues(alpha: 0.95),
        AppTheme.primary.withValues(alpha: 0.9),
      ],
    );
    final waterPaint = Paint()..shader = waterGradient.createShader(waterRect);
    canvas.drawRect(waterRect, waterPaint);

    // Su yüzeyi: ince parıltı çizgisi (dalgalı)
    if (waterLevel > 0.01) {
      final waveY = waterSurfaceY + 1.5 * math.sin(waveValue * 2 * math.pi);
      final surfacePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;
      final surfacePath = Path();
      surfacePath.moveTo(0, waveY);
      for (double x = 0; x <= w + 5; x += 3) {
        final y = waveY + 1.2 * math.sin((x / w) * 3 * math.pi + waveValue * 2 * math.pi);
        surfacePath.lineTo(x, y);
      }
      canvas.drawPath(surfacePath, surfacePaint);
    }

    canvas.restore();

    // Cam çerçevesini tekrar çiz (su üstünde kalsın)
    canvas.drawPath(bodyPath, glassStrokePaint);

    // Gözler
    final eyePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - w * 0.12, cy - h * 0.08), width: w * 0.12, height: h * 0.08),
      eyePaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx + w * 0.12, cy - h * 0.08), width: w * 0.12, height: h * 0.08),
      eyePaint,
    );
    final pupilPaint = Paint()
      ..color = const Color(0xFF1A1A)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx - w * 0.12, cy - h * 0.06), w * 0.04, pupilPaint);
    canvas.drawCircle(Offset(cx + w * 0.12, cy - h * 0.06), w * 0.04, pupilPaint);

    // Ağız: su seviyesine göre mutlu/orta/susamış ifade
    final mouthPaint = Paint()
      ..color = const Color(0xFF1A1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final mouthPath = Path();
    if (waterLevel >= 1.0) {
      // Mutlu (gülümseme)
      mouthPath.moveTo(cx - w * 0.1, cy + h * 0.05);
      mouthPath.quadraticBezierTo(cx, cy + h * 0.14, cx + w * 0.1, cy + h * 0.05);
    } else if (waterLevel >= 0.5) {
      // Nötr
      mouthPath.moveTo(cx - w * 0.08, cy + h * 0.04);
      mouthPath.lineTo(cx + w * 0.08, cy + h * 0.04);
    } else {
      // Susamış (üzgün)
      mouthPath.moveTo(cx - w * 0.08, cy + h * 0.02);
      mouthPath.quadraticBezierTo(cx, cy + h * 0.08, cx + w * 0.08, cy + h * 0.02);
    }
    canvas.drawPath(mouthPath, mouthPaint);

    // Parlaklık (cam üzerinde)
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;
    final highlightPath = Path();
    highlightPath.moveTo(cx - w * 0.08, cy - h * 0.2);
    highlightPath.quadraticBezierTo(
      cx - w * 0.05, cy - h * 0.35,
      cx + w * 0.05, cy - h * 0.15,
    );
    highlightPath.quadraticBezierTo(cx - w * 0.02, cy, cx - w * 0.08, cy - h * 0.2);
    highlightPath.close();
    canvas.drawPath(highlightPath, highlightPaint);

    // Yanındaki damla (su azken daha belirgin)
    if (waterLevel < 0.9) {
      final dropPaint = Paint()
        ..color = AppTheme.waterAccent.withValues(alpha: 0.8)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(cx + w * 0.42, cy - h * 0.1), w * 0.06, dropPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ThirstyCharacterPainter oldDelegate) {
    return oldDelegate.waterLevel != waterLevel || oldDelegate.waveValue != waveValue;
  }
}
