import 'package:flutter/material.dart';
import '../constants/colors.dart';

class RouteBadge extends StatelessWidget {
  final String routeNumber;
  final Color? color;
  final double size;
  final double fontSize;

  const RouteBadge({
    super.key,
    required this.routeNumber,
    this.color,
    this.size = 46.0,
    this.fontSize = 17.0,
  });

  @override
  Widget build(BuildContext context) {
    final bg = color ?? AppColors.primaryYellow;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.textPrimary.withOpacity(0.12), width: 1.2),
      ),
      child: Text(
        routeNumber,
        style: TextStyle(
          color: bg.computeLuminance() > 0.4 ? AppColors.textPrimary : Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}

class BusTagChip extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  const BusTagChip({
    super.key,
    required this.label,
    this.backgroundColor = AppColors.surfaceSubtle,
    this.textColor = AppColors.textSecondary,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class CrowdIndicator extends StatelessWidget {
  final int freeSeats;
  final String crowdLabel;

  const CrowdIndicator({
    super.key,
    required this.freeSeats,
    required this.crowdLabel,
  });

  Color get _color {
    if (freeSeats > 12) return AppColors.successGreen;
    if (freeSeats > 4) return AppColors.primaryYellow;
    if (freeSeats > 0) return AppColors.secondaryOrange;
    return AppColors.accentTomato;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _color,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            freeSeats > 0 ? '$freeSeats seats ($crowdLabel)' : crowdLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _color == AppColors.primaryYellow ? const Color(0xFFB78103) : _color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class DelayTag extends StatelessWidget {
  final int delayMinutes;

  const DelayTag({
    super.key,
    required this.delayMinutes,
  });

  @override
  Widget build(BuildContext context) {
    if (delayMinutes <= 0) {
      return const SizedBox.shrink();
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.accentTomato.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, size: 11, color: AppColors.accentTomato),
          const SizedBox(width: 4),
          Text(
            'Running $delayMinutes min late',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.accentTomato,
            ),
          ),
        ],
      ),
    );
  }
}
