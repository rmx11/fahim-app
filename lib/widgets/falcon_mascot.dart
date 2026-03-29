import 'package:flutter/material.dart';
import 'dart:math' as math;

/// The LinguaArab falcon mascot — drawn with CustomPainter.
/// Can show different moods and speech bubbles.
class FalconMascot extends StatefulWidget {
  final double size;
  final String mood; // 'happy', 'thinking', 'cheering', 'sleeping'
  final String? speechText;
  final bool animate;

  const FalconMascot({
    super.key,
    this.size = 100,
    this.mood = 'happy',
    this.speechText,
    this.animate = true,
  });

  @override
  State<FalconMascot> createState() => _FalconMascotState();
}

class _FalconMascotState extends State<FalconMascot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _bounceAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.speechText != null)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF66BB6A)
                    : const Color(0xFF1B5E20),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              widget.speechText!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF212121),
              ),
            ),
          ),
        AnimatedBuilder(
          animation: _bounceAnimation,
          builder: (context, child) {
            final offset = widget.animate
                ? math.sin(_bounceAnimation.value * math.pi) * 4
                : 0.0;
            return Transform.translate(
              offset: Offset(0, -offset),
              child: child,
            );
          },
          child: CustomPaint(
            size: Size(widget.size, widget.size * 1.2),
            painter: _FalconPainter(mood: widget.mood, isDark: isDark),
          ),
        ),
      ],
    );
  }
}

class _FalconPainter extends CustomPainter {
  final String mood;
  final bool isDark;

  _FalconPainter({required this.mood, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // ── Body (main oval) ──
    final bodyPaint = Paint()
      ..color = const Color(0xFF8D6E4C)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.55), width: w * 0.55, height: h * 0.5),
      bodyPaint,
    );

    // ── Belly (lighter) ──
    final bellyPaint = Paint()
      ..color = const Color(0xFFF5E6D0)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.6), width: w * 0.38, height: h * 0.32),
      bellyPaint,
    );

    // Belly spots
    final spotPaint = Paint()
      ..color = const Color(0xFFD4B896)
      ..style = PaintingStyle.fill;
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(
        Offset(cx - w * 0.08 + (i % 3) * w * 0.08, h * 0.55 + (i ~/ 3) * h * 0.06),
        w * 0.015,
        spotPaint,
      );
    }

    // ── Head ──
    final headPaint = Paint()
      ..color = const Color(0xFF5C4033)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.22), width: w * 0.48, height: h * 0.3),
      headPaint,
    );

    // ── Head crown / crest ──
    final crownPath = Path()
      ..moveTo(cx - w * 0.06, h * 0.08)
      ..quadraticBezierTo(cx, h * -0.02, cx + w * 0.06, h * 0.08)
      ..quadraticBezierTo(cx, h * 0.04, cx - w * 0.06, h * 0.08);
    canvas.drawPath(
      crownPath,
      Paint()..color = const Color(0xFF3E2723),
    );

    // ── Eye mask (white area) ──
    final eyeMaskPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    // Left eye area
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - w * 0.1, h * 0.2), width: w * 0.16, height: h * 0.12),
      eyeMaskPaint,
    );
    // Right eye area
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx + w * 0.1, h * 0.2), width: w * 0.16, height: h * 0.12),
      eyeMaskPaint,
    );

    // ── Eyes ──
    final eyePaint = Paint()..color = const Color(0xFF1A1A1A);
    final eyeSize = w * 0.045;

    if (mood == 'sleeping') {
      // Closed eyes (lines)
      final closedEye = Paint()
        ..color = const Color(0xFF1A1A1A)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx - w * 0.1, h * 0.2), width: w * 0.08, height: w * 0.04),
        0, math.pi, false, closedEye,
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx + w * 0.1, h * 0.2), width: w * 0.08, height: w * 0.04),
        0, math.pi, false, closedEye,
      );
    } else {
      canvas.drawCircle(Offset(cx - w * 0.1, h * 0.2), eyeSize, eyePaint);
      canvas.drawCircle(Offset(cx + w * 0.1, h * 0.2), eyeSize, eyePaint);

      // Eye shine
      final shinePaint = Paint()..color = Colors.white;
      canvas.drawCircle(
        Offset(cx - w * 0.1 + eyeSize * 0.3, h * 0.2 - eyeSize * 0.3),
        eyeSize * 0.35,
        shinePaint,
      );
      canvas.drawCircle(
        Offset(cx + w * 0.1 + eyeSize * 0.3, h * 0.2 - eyeSize * 0.3),
        eyeSize * 0.35,
        shinePaint,
      );

      // Happy eyes → curved eyebrows
      if (mood == 'happy' || mood == 'cheering') {
        final browPaint = Paint()
          ..color = const Color(0xFF3E2723)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        canvas.drawArc(
          Rect.fromCenter(center: Offset(cx - w * 0.1, h * 0.16), width: w * 0.12, height: w * 0.04),
          math.pi, math.pi, false, browPaint,
        );
        canvas.drawArc(
          Rect.fromCenter(center: Offset(cx + w * 0.1, h * 0.16), width: w * 0.12, height: w * 0.04),
          math.pi, math.pi, false, browPaint,
        );
      }
    }

    // ── Beak ──
    final beakPath = Path()
      ..moveTo(cx - w * 0.04, h * 0.26)
      ..lineTo(cx, h * 0.33)
      ..lineTo(cx + w * 0.04, h * 0.26)
      ..close();
    canvas.drawPath(
      beakPath,
      Paint()..color = const Color(0xFFFF8F00),
    );
    // Upper beak dark curve
    final upperBeak = Paint()
      ..color = const Color(0xFFE65100)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(cx - w * 0.04, h * 0.26),
      Offset(cx, h * 0.29),
      upperBeak,
    );
    canvas.drawLine(
      Offset(cx + w * 0.04, h * 0.26),
      Offset(cx, h * 0.29),
      upperBeak,
    );

    // ── Mouth expression ──
    if (mood == 'happy' || mood == 'cheering') {
      final smilePaint = Paint()
        ..color = const Color(0xFFE65100)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, h * 0.32), width: w * 0.06, height: w * 0.03),
        0, math.pi, false, smilePaint,
      );
    }

    // ── Wings ──
    final wingPaint = Paint()..color = const Color(0xFF6D4C30);

    // Left wing
    final leftWing = Path()
      ..moveTo(cx - w * 0.27, h * 0.42)
      ..quadraticBezierTo(cx - w * 0.45, h * 0.5, cx - w * 0.38, h * 0.7)
      ..quadraticBezierTo(cx - w * 0.25, h * 0.62, cx - w * 0.2, h * 0.5)
      ..close();
    canvas.drawPath(leftWing, wingPaint);

    // Right wing
    final rightWing = Path()
      ..moveTo(cx + w * 0.27, h * 0.42)
      ..quadraticBezierTo(cx + w * 0.45, h * 0.5, cx + w * 0.38, h * 0.7)
      ..quadraticBezierTo(cx + w * 0.25, h * 0.62, cx + w * 0.2, h * 0.5)
      ..close();
    canvas.drawPath(rightWing, wingPaint);

    // Wing tips (darker)
    final tipPaint = Paint()..color = const Color(0xFF3E2723);
    canvas.drawCircle(Offset(cx - w * 0.36, h * 0.68), w * 0.025, tipPaint);
    canvas.drawCircle(Offset(cx - w * 0.33, h * 0.67), w * 0.02, tipPaint);
    canvas.drawCircle(Offset(cx + w * 0.36, h * 0.68), w * 0.025, tipPaint);
    canvas.drawCircle(Offset(cx + w * 0.33, h * 0.67), w * 0.02, tipPaint);

    // Cheering wings raised
    if (mood == 'cheering') {
      final starPaint = Paint()..color = const Color(0xFFFFD54F);
      // Little stars around
      _drawStar(canvas, Offset(cx - w * 0.4, h * 0.35), w * 0.04, starPaint);
      _drawStar(canvas, Offset(cx + w * 0.4, h * 0.35), w * 0.04, starPaint);
      _drawStar(canvas, Offset(cx, h * 0.02), w * 0.03, starPaint);
    }

    // ── Feet ──
    final feetPaint = Paint()..color = const Color(0xFFFF8F00);
    // Left foot
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx - w * 0.08, h * 0.88), width: w * 0.12, height: h * 0.04),
        const Radius.circular(6),
      ),
      feetPaint,
    );
    // Right foot
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx + w * 0.08, h * 0.88), width: w * 0.12, height: h * 0.04),
        const Radius.circular(6),
      ),
      feetPaint,
    );

    // Toes
    final toePaint = Paint()
      ..color = const Color(0xFFE65100)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (var i = -1; i <= 1; i++) {
      canvas.drawLine(
        Offset(cx - w * 0.08 + i * w * 0.025, h * 0.9),
        Offset(cx - w * 0.08 + i * w * 0.035, h * 0.93),
        toePaint,
      );
      canvas.drawLine(
        Offset(cx + w * 0.08 + i * w * 0.025, h * 0.9),
        Offset(cx + w * 0.08 + i * w * 0.035, h * 0.93),
        toePaint,
      );
    }

    // ── Saudi / Arabic headband (optional subtle cultural touch) ──
    final bandPaint = Paint()
      ..color = isDark ? const Color(0xFF66BB6A) : const Color(0xFF1B5E20)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, h * 0.17), width: w * 0.44, height: h * 0.08),
      math.pi * 0.85, math.pi * 0.3, false, bandPaint,
    );
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + (i * 4 * math.pi / 5);
      final point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FalconPainter oldDelegate) =>
      mood != oldDelegate.mood || isDark != oldDelegate.isDark;
}

/// Convenience: Falcon with a speech bubble between lessons
class FalconEncouragement extends StatelessWidget {
  final String? customMessage;

  const FalconEncouragement({super.key, this.customMessage});

  static const _messages = [
    'يلا نكمل! أنت بطل! 💪',
    'ممتاز! كمّل وراح تتعلم أكثر!',
    'أنا فخور فيك! واصل!',
    'كل درس يقربك من الهدف!',
    'هيا بنا! المغامرة تستمر! 🌟',
    'رائع! أنت نجم الإنجليزية!',
    'لا تستسلم! أنت قريب!',
  ];

  @override
  Widget build(BuildContext context) {
    final message = customMessage ??
        _messages[DateTime.now().millisecond % _messages.length];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: FalconMascot(
        size: 70,
        mood: 'happy',
        speechText: message,
        animate: true,
      ),
    );
  }
}
