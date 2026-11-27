import 'package:flutter/material.dart';
import '../constants/colors.dart';

class CartoonBusSide extends StatelessWidget {
  final double width;
  final double height;
  final bool isAc;
  final Color primaryColor;
  final Color stripeColor;

  const CartoonBusSide({
    super.key,
    this.width = 160,
    this.height = 90,
    this.isAc = false,
    this.primaryColor = AppColors.primaryYellow,
    this.stripeColor = const Color(0xFFF57C00),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _CartoonBusSidePainter(
          isAc: isAc,
          primaryColor: primaryColor,
          stripeColor: stripeColor,
        ),
      ),
    );
  }
}

class _CartoonBusSidePainter extends CustomPainter {
  final bool isAc;
  final Color primaryColor;
  final Color stripeColor;

  _CartoonBusSidePainter({
    required this.isAc,
    required this.primaryColor,
    required this.stripeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyPaint = Paint()..color = primaryColor..style = PaintingStyle.fill;
    final stripePaint = Paint()..color = stripeColor..style = PaintingStyle.fill;
    final outlinePaint = Paint()
      ..color = AppColors.textPrimary
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final windowPaint = Paint()..color = const Color(0xFFE8F4F8)..style = PaintingStyle.fill;
    final glassShine = Paint()..color = Colors.white.withOpacity(0.6)..style = PaintingStyle.fill;
    final wheelWellPaint = Paint()..color = AppColors.textPrimary..style = PaintingStyle.fill;
    final tirePaint = Paint()..color = const Color(0xFF263238)..style = PaintingStyle.fill;
    final rimPaint = Paint()..color = Colors.white..style = PaintingStyle.fill;
    final headlightPaint = Paint()..color = const Color(0xFFFFEB3B)..style = PaintingStyle.fill;
    final taillightPaint = Paint()..color = const Color(0xFFE53935)..style = PaintingStyle.fill;

    // AC roof unit if AC bus
    if (isAc) {
      final acRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.35, h * 0.04, w * 0.35, h * 0.12),
        const Radius.circular(6),
      );
      canvas.drawRRect(acRect, Paint()..color = const Color(0xFFCFD8DC)..style = PaintingStyle.fill);
      canvas.drawRRect(acRect, outlinePaint);
      // Small AC vents
      for (int i = 0; i < 4; i++) {
        canvas.drawLine(
          Offset(w * (0.40 + i * 0.06), h * 0.07),
          Offset(w * (0.40 + i * 0.06), h * 0.13),
          Paint()..color = AppColors.textPrimary..strokeWidth = 1.5,
        );
      }
    }

    // Bus Main Body
    final bodyPath = Path()
      ..moveTo(w * 0.06, h * 0.72) // rear bottom
      ..lineTo(w * 0.06, h * 0.28) // rear up
      ..quadraticBezierTo(w * 0.06, h * 0.16, w * 0.16, h * 0.16) // rear top curve
      ..lineTo(w * 0.82, h * 0.16) // roof line
      ..quadraticBezierTo(w * 0.94, h * 0.16, w * 0.98, h * 0.34) // front windshield slant
      ..lineTo(w * 0.98, h * 0.68) // front bumper down
      ..quadraticBezierTo(w * 0.98, h * 0.74, w * 0.92, h * 0.74) // front bottom curve
      ..lineTo(w * 0.84, h * 0.74) // front wheel cutout start
      ..arcToPoint(Offset(w * 0.66, h * 0.74), radius: Radius.circular(w * 0.09), clockwise: false)
      ..lineTo(w * 0.36, h * 0.74) // middle underbody
      ..arcToPoint(Offset(w * 0.18, h * 0.74), radius: Radius.circular(w * 0.09), clockwise: false)
      ..lineTo(w * 0.06, h * 0.74)
      ..close();

    canvas.drawPath(bodyPath, bodyPaint);

    // Decorative Orange / Accent Stripe across lower body
    final stripeRect = Rect.fromLTWH(w * 0.06, h * 0.52, w * 0.92, h * 0.12);
    canvas.save();
    canvas.clipPath(bodyPath);
    canvas.drawRect(stripeRect, stripePaint);

    // Lower trim stripe
    final trimRect = Rect.fromLTWH(w * 0.06, h * 0.68, w * 0.92, h * 0.05);
    canvas.drawRect(trimRect, Paint()..color = const Color(0xFF2B2118)..style = PaintingStyle.fill);
    canvas.restore();

    canvas.drawPath(bodyPath, outlinePaint);

    // Windows (Driver + Passengers)
    final windowY = h * 0.24;
    final windowH = h * 0.24;
    final windowRadius = Radius.circular(w * 0.03);

    // Front Windshield
    final frontWin = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.76, windowY, w * 0.19, windowH),
      topRight: Radius.circular(w * 0.06),
      bottomRight: Radius.circular(w * 0.02),
      topLeft: windowRadius,
      bottomLeft: windowRadius,
    );
    canvas.drawRRect(frontWin, windowPaint);
    canvas.drawRRect(frontWin, outlinePaint);

    // Side Passenger Windows (3 large square windows)
    final winWidth = w * 0.16;
    for (int i = 0; i < 3; i++) {
      final winX = w * (0.12 + i * 0.20);
      final winRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(winX, windowY, winWidth, windowH),
        windowRadius,
      );
      canvas.drawRRect(winRect, windowPaint);
      canvas.drawRRect(winRect, outlinePaint);

      // Glass diagonal highlight
      final shinePath = Path()
        ..moveTo(winX + winWidth * 0.2, windowY + windowH)
        ..lineTo(winX + winWidth * 0.6, windowY)
        ..lineTo(winX + winWidth * 0.8, windowY)
        ..lineTo(winX + winWidth * 0.4, windowY + windowH)
        ..close();
      canvas.drawPath(shinePath, glassShine);
    }

    // Front Headlight
    final hlRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.94, h * 0.56, w * 0.05, h * 0.09),
      const Radius.circular(3),
    );
    canvas.drawRRect(hlRect, headlightPaint);
    canvas.drawRRect(hlRect, outlinePaint);

    // Rear Taillight
    final tlRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.055, h * 0.54, w * 0.035, h * 0.10),
      const Radius.circular(2),
    );
    canvas.drawRRect(tlRect, taillightPaint);
    canvas.drawRRect(tlRect, outlinePaint);

    // Rear Wheel
    final rWheelCenter = Offset(w * 0.27, h * 0.76);
    final wheelRadius = w * 0.082;
    canvas.drawCircle(rWheelCenter, wheelRadius, tirePaint);
    canvas.drawCircle(rWheelCenter, wheelRadius, outlinePaint);
    canvas.drawCircle(rWheelCenter, wheelRadius * 0.48, rimPaint);
    canvas.drawCircle(rWheelCenter, wheelRadius * 0.18, wheelWellPaint);

    // Front Wheel
    final fWheelCenter = Offset(w * 0.75, h * 0.76);
    canvas.drawCircle(fWheelCenter, wheelRadius, tirePaint);
    canvas.drawCircle(fWheelCenter, wheelRadius, outlinePaint);
    canvas.drawCircle(fWheelCenter, wheelRadius * 0.48, rimPaint);
    canvas.drawCircle(fWheelCenter, wheelRadius * 0.18, wheelWellPaint);
  }

  @override
  bool shouldRepaint(covariant _CartoonBusSidePainter oldDelegate) {
    return oldDelegate.isAc != isAc ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.stripeColor != stripeColor;
  }
}
