import 'package:flutter/material.dart';
import '../constants/colors.dart';

enum MascotExpression {
  happy,
  waiting,
  sleepy,
  celebrating,
}

class BusMascot extends StatefulWidget {
  final double size;
  final MascotExpression expression;
  final bool animate;

  const BusMascot({
    super.key,
    this.size = 120,
    this.expression = MascotExpression.happy,
    this.animate = true,
  });

  @override
  State<BusMascot> createState() => _BusMascotState();
}

class _BusMascotState extends State<BusMascot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _bounceAnimation = Tween<double>(begin: 0.0, end: -6.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(BusMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bounceAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, widget.animate ? _bounceAnimation.value : 0),
          child: CustomPaint(
            size: Size(widget.size, widget.size * 0.95),
            painter: MascotPainter(expression: widget.expression),
          ),
        );
      },
    );
  }
}

class MascotPainter extends CustomPainter {
  final MascotExpression expression;

  MascotPainter({required this.expression});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Paints
    final bodyPaint = Paint()..color = AppColors.primaryYellow..style = PaintingStyle.fill;
    final roofPaint = Paint()..color = const Color(0xFFFFB300)..style = PaintingStyle.fill;
    final bumperPaint = Paint()..color = const Color(0xFF2B2118)..style = PaintingStyle.fill;
    final windowPaint = Paint()..color = const Color(0xFFEBF5FB)..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = AppColors.textPrimary
      ..strokeWidth = w * 0.024
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final detailStroke = Paint()
      ..color = AppColors.textPrimary
      ..strokeWidth = w * 0.02
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final blushPaint = Paint()..color = const Color(0xFFFFAB91).withOpacity(0.6)..style = PaintingStyle.fill;
    final wheelPaint = Paint()..color = const Color(0xFF37474F)..style = PaintingStyle.fill;
    final hubcapPaint = Paint()..color = Colors.white..style = PaintingStyle.fill;
    final headlightPaint = Paint()..color = Colors.white..style = PaintingStyle.fill;
    final headlightBorder = Paint()..color = AppColors.textPrimary..strokeWidth = w * 0.016..style = PaintingStyle.stroke;

    // Wheels
    final wheelRadius = w * 0.09;
    final wheelY = h * 0.88;
    canvas.drawCircle(Offset(w * 0.22, wheelY), wheelRadius, wheelPaint);
    canvas.drawCircle(Offset(w * 0.22, wheelY), wheelRadius, strokePaint);
    canvas.drawCircle(Offset(w * 0.22, wheelY), wheelRadius * 0.45, hubcapPaint);

    canvas.drawCircle(Offset(w * 0.78, wheelY), wheelRadius, wheelPaint);
    canvas.drawCircle(Offset(w * 0.78, wheelY), wheelRadius, strokePaint);
    canvas.drawCircle(Offset(w * 0.78, wheelY), wheelRadius * 0.45, hubcapPaint);

    // Main Bus Body (Curved Rounded Rect)
    final bodyRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.08, h * 0.18, w * 0.84, h * 0.68),
      topLeft: Radius.circular(w * 0.28),
      topRight: Radius.circular(w * 0.28),
      bottomLeft: Radius.circular(w * 0.16),
      bottomRight: Radius.circular(w * 0.16),
    );
    canvas.drawRRect(bodyRect, bodyPaint);
    canvas.drawRRect(bodyRect, strokePaint);

    // Roof cap / hat accent
    final roofRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.2, h * 0.12, w * 0.6, h * 0.1),
      topLeft: Radius.circular(w * 0.1),
      topRight: Radius.circular(w * 0.1),
      bottomLeft: Radius.circular(w * 0.04),
      bottomRight: Radius.circular(w * 0.04),
    );
    canvas.drawRRect(roofRect, roofPaint);
    canvas.drawRRect(roofRect, strokePaint);

    // Destination board on top "BARODA"
    final signRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.19, w * 0.44, h * 0.09),
      Radius.circular(w * 0.03),
    );
    canvas.drawRRect(signRect, Paint()..color = const Color(0xFF2B2118)..style = PaintingStyle.fill);
    // Draw dots representing "BARODA" LED
    final ledPaint = Paint()..color = AppColors.primaryYellow..style = PaintingStyle.fill;
    for (int i = 0; i < 7; i++) {
      canvas.drawCircle(Offset(w * 0.33 + i * (w * 0.055), h * 0.235), w * 0.012, ledPaint);
    }

    // Front Windshield (Big friendly window)
    final windowRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.16, h * 0.30, w * 0.68, h * 0.30),
      topLeft: Radius.circular(w * 0.16),
      topRight: Radius.circular(w * 0.16),
      bottomLeft: Radius.circular(w * 0.08),
      bottomRight: Radius.circular(w * 0.08),
    );
    canvas.drawRRect(windowRect, windowPaint);
    canvas.drawRRect(windowRect, strokePaint);

    // Wiper detail
    canvas.drawLine(Offset(w * 0.5, h * 0.58), Offset(w * 0.44, h * 0.42), detailStroke);
    canvas.drawLine(Offset(w * 0.5, h * 0.58), Offset(w * 0.58, h * 0.44), detailStroke);

    // Cheeks
    canvas.drawOval(Rect.fromLTWH(w * 0.16, h * 0.64, w * 0.12, h * 0.06), blushPaint);
    canvas.drawOval(Rect.fromLTWH(w * 0.72, h * 0.64, w * 0.12, h * 0.06), blushPaint);

    // Headlights
    final leftLight = Rect.fromLTWH(w * 0.12, h * 0.68, w * 0.11, h * 0.11);
    final rightLight = Rect.fromLTWH(w * 0.77, h * 0.68, w * 0.11, h * 0.11);
    canvas.drawOval(leftLight, headlightPaint);
    canvas.drawOval(leftLight, headlightBorder);
    canvas.drawOval(rightLight, headlightPaint);
    canvas.drawOval(rightLight, headlightBorder);

    // Front Grille
    for (int i = 0; i < 3; i++) {
      canvas.drawLine(
        Offset(w * 0.38, h * (0.75 + i * 0.035)),
        Offset(w * 0.62, h * (0.75 + i * 0.035)),
        detailStroke,
      );
    }

    // Front Bumper
    final bumperRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.20, h * 0.83, w * 0.60, h * 0.065),
      Radius.circular(w * 0.03),
    );
    canvas.drawRRect(bumperRect, bumperPaint);

    // EYES & MOUTH based on Expression
    _drawFace(canvas, size, w, h, detailStroke);
  }

  void _drawFace(Canvas canvas, Size size, double w, double h, Paint stroke) {
    final eyePaint = Paint()..color = AppColors.textPrimary..style = PaintingStyle.fill;
    final pupilPaint = Paint()..color = Colors.white..style = PaintingStyle.fill;

    switch (expression) {
      case MascotExpression.happy:
        // Curved happy eyes ^  ^
        final pathLeft = Path()
          ..moveTo(w * 0.32, h * 0.46)
          ..quadraticBezierTo(w * 0.37, h * 0.38, w * 0.42, h * 0.46);
        final pathRight = Path()
          ..moveTo(w * 0.58, h * 0.46)
          ..quadraticBezierTo(w * 0.63, h * 0.38, w * 0.68, h * 0.46);
        canvas.drawPath(pathLeft, stroke);
        canvas.drawPath(pathRight, stroke);

        // Big smile
        final smile = Path()
          ..moveTo(w * 0.44, h * 0.65)
          ..quadraticBezierTo(w * 0.50, h * 0.72, w * 0.56, h * 0.65);
        canvas.drawPath(smile, stroke);
        break;

      case MascotExpression.waiting:
        // Big round curious eyes looking right
        canvas.drawCircle(Offset(w * 0.37, h * 0.44), w * 0.05, eyePaint);
        canvas.drawCircle(Offset(w * 0.39, h * 0.43), w * 0.02, pupilPaint);

        canvas.drawCircle(Offset(w * 0.63, h * 0.44), w * 0.05, eyePaint);
        canvas.drawCircle(Offset(w * 0.65, h * 0.43), w * 0.02, pupilPaint);

        // Curious small 'o' mouth
        canvas.drawCircle(Offset(w * 0.50, h * 0.66), w * 0.03, stroke);
        break;

      case MascotExpression.sleepy:
        // Closed horizontal sleepy eyes
        canvas.drawLine(Offset(w * 0.32, h * 0.44), Offset(w * 0.42, h * 0.44), stroke);
        canvas.drawLine(Offset(w * 0.58, h * 0.44), Offset(w * 0.68, h * 0.44), stroke);

        // Snoozing gently
        final sleepMouth = Path()
          ..moveTo(w * 0.46, h * 0.66)
          ..quadraticBezierTo(w * 0.50, h * 0.63, w * 0.54, h * 0.66);
        canvas.drawPath(sleepMouth, stroke);

        // Small "Z" bubbles
        final textPainter = TextPainter(
          text: const TextSpan(
            text: 'z Z',
            style: TextStyle(
              color: AppColors.accentTomato,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        textPainter.paint(canvas, Offset(w * 0.72, h * 0.22));
        break;

      case MascotExpression.celebrating:
        // Wide cheerful eyes with star sparkle
        final pathLeft = Path()
          ..moveTo(w * 0.32, h * 0.46)
          ..quadraticBezierTo(w * 0.37, h * 0.37, w * 0.42, h * 0.46);
        final pathRight = Path()
          ..moveTo(w * 0.58, h * 0.46)
          ..quadraticBezierTo(w * 0.63, h * 0.37, w * 0.68, h * 0.46);
        canvas.drawPath(pathLeft, stroke);
        canvas.drawPath(pathRight, stroke);

        // Open laughing mouth
        final openMouth = Path()
          ..moveTo(w * 0.42, h * 0.63)
          ..quadraticBezierTo(w * 0.50, h * 0.73, w * 0.58, h * 0.63)
          ..close();
        canvas.drawPath(openMouth, Paint()..color = const Color(0xFFD84315)..style = PaintingStyle.fill);
        canvas.drawPath(openMouth, stroke);

        // Sparkle stars
        _drawStar(canvas, Offset(w * 0.12, h * 0.25), w * 0.05);
        _drawStar(canvas, Offset(w * 0.86, h * 0.28), w * 0.06);
        break;
    }
  }

  void _drawStar(Canvas canvas, Offset center, double r) {
    final paint = Paint()..color = AppColors.accentTomato..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - r);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant MascotPainter oldDelegate) {
    return oldDelegate.expression != expression;
  }
}
