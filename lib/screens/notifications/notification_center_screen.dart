import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/colors.dart';
import '../../core/widgets/mascot.dart';
import '../../models/app_notification.dart';
import '../../providers/app_state.dart';

class NotificationCenterScreen extends StatelessWidget {
  const NotificationCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final notifs = appState.appNotifications;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications & Alerts'),
        centerTitle: false,
        actions: [
          if (notifs.isNotEmpty)
            TextButton(
              onPressed: () => appState.markAllNotificationsRead(),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: notifs.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  BusMascot(size: 90, expression: MascotExpression.happy),
                  SizedBox(height: 16),
                  Text(
                    'All caught up!',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'You will receive live arrival alerts and trip updates here.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              itemCount: notifs.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = notifs[index];
                return Dismissible(
                  key: Key(item.id),
                  onDismissed: (_) {
                    appState.markNotificationRead(item.id);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: item.isRead ? AppColors.surface : const Color(0xFFFFF9E6),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: item.isRead ? AppColors.borderLight : AppColors.primaryYellow,
                        width: item.isRead ? 1.0 : 1.5,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _getNotificationColor(item.type).withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(_getNotificationIcon(item.type), color: _getNotificationColor(item.type), size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: item.isRead ? FontWeight.w700 : FontWeight.w900,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    DateFormat('h:mm a').format(item.timestamp),
                                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.body,
                                style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.busArrived:
        return Icons.directions_bus_rounded;
      case NotificationType.busApproaching:
        return Icons.timer_outlined;
      case NotificationType.ticketConfirmed:
        return Icons.confirmation_number_outlined;
      case NotificationType.passIssued:
        return Icons.card_membership_rounded;
      case NotificationType.passExpiring:
        return Icons.warning_amber_rounded;
      case NotificationType.tripCompleted:
        return Icons.check_circle_outline_rounded;
    }
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.busArrived:
        return AppColors.accentTomato;
      case NotificationType.busApproaching:
        return const Color(0xFFF57C00);
      case NotificationType.ticketConfirmed:
        return const Color(0xFF2E7D32);
      case NotificationType.passIssued:
        return const Color(0xFF1976D2);
      case NotificationType.passExpiring:
        return AppColors.accentTomato;
      case NotificationType.tripCompleted:
        return const Color(0xFF2E7D32);
    }
  }
}
