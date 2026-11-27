import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';

class HomeMapCard extends StatelessWidget {
  final VoidCallback onTap;

  const HomeMapCard({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: const Color(0xFFF3ECE0),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.borderLight, width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Custom map art with roads, river, trees, clouds
            Positioned.fill(
              child: CustomPaint(
                painter: _HomeMapPainter(),
              ),
            ),
            // Floating badge at bottom left
            Positioned(
              left: 14,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.radar_rounded, size: 14, color: AppColors.accentTomato),
                    SizedBox(width: 6),
                    Text(
                      'Live Transit Radar • 43 Lines',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Background terrain fill
    final bgPaint = Paint()..color = const Color(0xFFEFE8DB)..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // River Vishwamitri curve
    final riverPaint = Paint()
      ..color = const Color(0xFFD6E9F5)
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final riverPath = Path()
      ..moveTo(w * 0.15, 0)
      ..cubicTo(w * 0.22, h * 0.4, w * 0.18, h * 0.6, w * 0.35, h);
    canvas.drawPath(riverPath, riverPaint);

    // Road network
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final minorRoadPaint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke;

    // Major arteries
    canvas.drawLine(Offset(0, h * 0.32), Offset(w, h * 0.38), roadPaint);
    canvas.drawLine(Offset(w * 0.45, 0), Offset(w * 0.52, h), roadPaint);
    canvas.drawLine(Offset(0, h * 0.72), Offset(w, h * 0.65), roadPaint);
    canvas.drawLine(Offset(w * 0.8, 0), Offset(w * 0.75, h), roadPaint);

    // Minor streets
    canvas.drawLine(Offset(w * 0.1, h * 0.1), Offset(w * 0.4, h * 0.5), minorRoadPaint);
    canvas.drawLine(Offset(w * 0.5, h * 0.2), Offset(w * 0.9, h * 0.25), minorRoadPaint);
    canvas.drawLine(Offset(w * 0.3, h * 0.8), Offset(w * 0.7, h * 0.85), minorRoadPaint);

    // Red Transit Polyline (like Reference A)
    final transitPaint = Paint()
      ..color = const Color(0xFFE53935)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final transitPath = Path()
      ..moveTo(w * 0.08, h * 0.33)
      ..lineTo(w * 0.35, h * 0.35)
      ..lineTo(w * 0.52, h * 0.52)
      ..lineTo(w * 0.76, h * 0.32)
      ..lineTo(w * 0.92, h * 0.42);
    canvas.drawPath(transitPath, transitPaint);

    // Station points on polyline
    final dotPaint = Paint()..color = const Color(0xFFE53935)..style = PaintingStyle.fill;
    final whiteDot = Paint()..color = Colors.white..style = PaintingStyle.fill;
    final points = [
      Offset(w * 0.08, h * 0.33),
      Offset(w * 0.35, h * 0.35),
      Offset(w * 0.52, h * 0.52),
      Offset(w * 0.76, h * 0.32),
      Offset(w * 0.92, h * 0.42),
    ];
    for (final pt in points) {
      canvas.drawCircle(pt, 4.5, dotPaint);
      canvas.drawCircle(pt, 2.2, whiteDot);
    }

    // Playful micro-details: tiny trees and cute clouds
    _drawTree(canvas, Offset(w * 0.38, h * 0.20));
    _drawTree(canvas, Offset(w * 0.62, h * 0.75));
    _drawTree(canvas, Offset(w * 0.85, h * 0.15));

    _drawCloud(canvas, Offset(w * 0.82, h * 0.65), 18);
    _drawCloud(canvas, Offset(w * 0.22, h * 0.80), 14);
  }

  void _drawTree(Canvas canvas, Offset pos) {
    final trunk = Paint()..color = const Color(0xFF8D6E63)..strokeWidth = 2;
    canvas.drawLine(pos, Offset(pos.dx, pos.dy + 6), trunk);
    final crown = Paint()..color = const Color(0xFF81C784)..style = PaintingStyle.fill;
    canvas.drawCircle(pos, 5, crown);
  }

  void _drawCloud(Canvas canvas, Offset pos, double w) {
    final cloudPaint = Paint()..color = Colors.white.withOpacity(0.85)..style = PaintingStyle.fill;
    canvas.drawCircle(pos, w * 0.35, cloudPaint);
    canvas.drawCircle(Offset(pos.dx + w * 0.25, pos.dy - w * 0.1), w * 0.4, cloudPaint);
    canvas.drawCircle(Offset(pos.dx + w * 0.5, pos.dy), w * 0.3, cloudPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
