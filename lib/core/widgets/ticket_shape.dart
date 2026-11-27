import 'package:flutter/material.dart';
import '../constants/colors.dart';

class TicketCard extends StatelessWidget {
  final Widget child;
  final double notchRadius;
  final double notchPositionFactor; // 0.0 to 1.0 down the card
  final Color backgroundColor;
  final Color borderColor;
  final double borderWidth;

  const TicketCard({
    super.key,
    required this.child,
    this.notchRadius = 14.0,
    this.notchPositionFactor = 0.35,
    this.backgroundColor = Colors.white,
    this.borderColor = AppColors.borderLight,
    this.borderWidth = 1.2,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TicketBorderPainter(
        notchRadius: notchRadius,
        notchPositionFactor: notchPositionFactor,
        backgroundColor: backgroundColor,
        borderColor: borderColor,
        borderWidth: borderWidth,
      ),
      child: ClipPath(
        clipper: _TicketClipper(
          notchRadius: notchRadius,
          notchPositionFactor: notchPositionFactor,
        ),
        child: Container(
          color: Colors.transparent,
          child: child,
        ),
      ),
    );
  }
}

class _TicketClipper extends CustomClipper<Path> {
  final double notchRadius;
  final double notchPositionFactor;

  _TicketClipper({
    required this.notchRadius,
    required this.notchPositionFactor,
  });

  @override
  Path getClip(Size size) {
    return _buildTicketPath(size, notchRadius, notchPositionFactor);
  }

  @override
  bool shouldReclip(covariant _TicketClipper oldClipper) {
    return oldClipper.notchRadius != notchRadius ||
        oldClipper.notchPositionFactor != notchPositionFactor;
  }
}

class _TicketBorderPainter extends CustomPainter {
  final double notchRadius;
  final double notchPositionFactor;
  final Color backgroundColor;
  final Color borderColor;
  final double borderWidth;

  _TicketBorderPainter({
    required this.notchRadius,
    required this.notchPositionFactor,
    required this.backgroundColor,
    required this.borderColor,
    required this.borderWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildTicketPath(size, notchRadius, notchPositionFactor);

    final fillPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    if (borderWidth > 0) {
      final borderPaint = Paint()
        ..color = borderColor
        ..strokeWidth = borderWidth
        ..style = PaintingStyle.stroke;
      canvas.drawPath(path, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TicketBorderPainter oldDelegate) {
    return oldDelegate.notchRadius != notchRadius ||
        oldDelegate.notchPositionFactor != notchPositionFactor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor;
  }
}

Path _buildTicketPath(Size size, double notchRadius, double notchFactor) {
  final path = Path();
  const cornerRadius = 24.0;
  final notchY = size.height * notchFactor;

  path.moveTo(cornerRadius, 0);

  // Top edge
  path.lineTo(size.width - cornerRadius, 0);
  path.arcToPoint(
    Offset(size.width, cornerRadius),
    radius: const Radius.circular(cornerRadius),
  );

  // Right edge down to notch
  path.lineTo(size.width, notchY - notchRadius);
  path.arcToPoint(
    Offset(size.width, notchY + notchRadius),
    radius: Radius.circular(notchRadius),
    clockwise: false,
  );

  // Right edge down to bottom corner
  path.lineTo(size.width, size.height - cornerRadius);
  path.arcToPoint(
    Offset(size.width - cornerRadius, size.height),
    radius: const Radius.circular(cornerRadius),
  );

  // Bottom edge
  path.lineTo(cornerRadius, size.height);
  path.arcToPoint(
    Offset(0, size.height - cornerRadius),
    radius: const Radius.circular(cornerRadius),
  );

  // Left edge up to notch
  path.lineTo(0, notchY + notchRadius);
  path.arcToPoint(
    Offset(0, notchY - notchRadius),
    radius: Radius.circular(notchRadius),
    clockwise: false,
  );

  // Left edge up to top corner
  path.lineTo(0, cornerRadius);
  path.arcToPoint(
    const Offset(cornerRadius, 0),
    radius: const Radius.circular(cornerRadius),
  );

  path.close();
  return path;
}

class DashedDivider extends StatelessWidget {
  final double height;
  final Color color;
  final double dashWidth;
  final double dashGap;

  const DashedDivider({
    super.key,
    this.height = 1.5,
    this.color = AppColors.borderLight,
    this.dashWidth = 6.0,
    this.dashGap = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        final dashCount = (boxWidth / (dashWidth + dashGap)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: height,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
