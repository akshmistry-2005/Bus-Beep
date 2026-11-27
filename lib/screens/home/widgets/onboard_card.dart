import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/widgets/cartoon_bus.dart';
import '../../../core/widgets/pulse_dot.dart';

class OnboardCard extends StatelessWidget {
  final String plateNumber;
  final String routeNumber;
  final String driverName;
  final String pickUpStop;
  final String destinationStop;
  final String liveEtaText;
  final bool isAc;
  final VoidCallback onTap;

  const OnboardCard({
    super.key,
    required this.plateNumber,
    required this.routeNumber,
    required this.driverName,
    required this.pickUpStop,
    required this.destinationStop,
    required this.liveEtaText,
    this.isAc = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: AppColors.primaryYellow,
          borderRadius: BorderRadius.circular(24),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Vehicle illustration bleeding off the right
            Positioned(
              right: -15,
              bottom: 10,
              child: CartoonBusSide(
                width: 150,
                height: 82,
                isAc: isAc,
                primaryColor: const Color(0xFFF9A825),
                stripeColor: const Color(0xFFE65100),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top: Driver avatar & Plate & Route & Live ETA
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Driver circular avatar
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(0xFF2B2118),
                        child: Text(
                          driverName.isNotEmpty ? driverName[0] : 'D',
                          style: const TextStyle(
                            color: AppColors.primaryYellow,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                plateNumber,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimary,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2B2118),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  routeNumber,
                                  style: const TextStyle(
                                    color: AppColors.primaryYellow,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            driverName,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Live ETA pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const PulseDot(size: 6, color: AppColors.accentTomato),
                            const SizedBox(width: 6),
                            Text(
                              liveEtaText,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Bottom: Pick Up and Destination
                  Row(
                    children: [
                      Expanded(child: _buildStopBlock('Pick Up', pickUpStop)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildStopBlock('Destination', destinationStop)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStopBlock(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
