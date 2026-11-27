import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/constants/colors.dart';
import '../../core/widgets/mascot.dart';
import '../../models/ticket.dart';
import '../../models/pass.dart';
import '../../providers/app_state.dart';
import 'ticket_screen.dart';

class TicketsTab extends StatefulWidget {
  final VoidCallback onApplyPass;

  const TicketsTab({
    super.key,
    required this.onApplyPass,
  });

  @override
  State<TicketsTab> createState() => _TicketsTabState();
}

class _TicketsTabState extends State<TicketsTab> {
  int _segmentedIndex = 0; // 0 for Tickets, 1 for Passes

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Rides & Passes'),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Segmented Control: Tickets | Passes
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildSegmentButton(
                      title: 'Tickets (${appState.tickets.length})',
                      isSelected: _segmentedIndex == 0,
                      onTap: () => setState(() => _segmentedIndex = 0),
                    ),
                  ),
                  Expanded(
                    child: _buildSegmentButton(
                      title: 'Passes (${appState.passes.length})',
                      isSelected: _segmentedIndex == 1,
                      onTap: () => setState(() => _segmentedIndex = 1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Content view
          Expanded(
            child: _segmentedIndex == 0
                ? _buildTicketsView(appState)
                : _buildPassesView(appState),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentButton({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryYellow : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4)]
              : null,
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildTicketsView(AppState appState) {
    final tickets = appState.tickets;
    if (tickets.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            BusMascot(size: 90, expression: MascotExpression.waiting),
            SizedBox(height: 16),
            Text(
              'No tickets yet',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            SizedBox(height: 6),
            Text(
              'Hop on any Vadodara bus and tap "I\'m on this bus" to pay exact fare.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    final active = tickets.where((t) => t.status == TicketStatus.active).toList();
    final past = tickets.where((t) => t.status != TicketStatus.active).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      children: [
        if (active.isNotEmpty) ...[
          const Text(
            'Active Tickets',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 10),
          ...active.map((t) => _buildMiniTicketCard(t, true)),
          const SizedBox(height: 16),
        ],
        if (past.isNotEmpty) ...[
          const Text(
            'Past Trips',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 10),
          ...past.map((t) => _buildMiniTicketCard(t, false)),
        ],
      ],
    );
  }

  Widget _buildMiniTicketCard(Ticket t, bool isActive) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? AppColors.primaryYellow : AppColors.borderLight,
          width: isActive ? 1.8 : 1.2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => TicketScreen(ticket: t),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primaryYellow : AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  t.routeNumber,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${t.fromStop} → ${t.toStop}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${DateFormat("d MMM, h:mm a").format(t.issuedAt)} • ${t.busPlateNumber}',
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${t.farePaid}',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    isActive ? 'Active' : 'Completed',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isActive ? const Color(0xFFB78103) : const Color(0xFF2E7D32),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPassesView(AppState appState) {
    final passes = appState.passes;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      children: [
        // Shortcut to apply for pass
        ElevatedButton.icon(
          onPressed: widget.onApplyPass,
          icon: const Icon(Icons.add_card_rounded, size: 18),
          label: const Text('Apply for New Pass (Save up to 50%)'),
        ),
        const SizedBox(height: 18),

        if (passes.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Column(
                children: const [
                  BusMascot(size: 90, expression: MascotExpression.waiting),
                  SizedBox(height: 14),
                  Text(
                    'No passes found',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          )
        else
          ...passes.map((p) => _buildPassCard(p, appState)),
      ],
    );
  }

  Widget _buildPassCard(BusPass pass, AppState appState) {
    final isExpired = pass.daysRemaining <= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderLight, width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top badges (responsive wrap to prevent overflow)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: pass.isAc ? const Color(0xFFE3F2FD) : const Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          pass.isAc ? 'AC Bus Pass' : 'City Non-AC Pass',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: pass.isAc ? const Color(0xFF1976D2) : const Color(0xFFE65100),
                          ),
                        ),
                      ),
                      if (pass.isStudent)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Student Concession',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  pass.id,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Route & Name
            Text(
              '${pass.fromDestination} ↔ ${pass.toDestination}',
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Issued to ${pass.passengerName} (${pass.phoneNumber})',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (pass.studentInstitute != null) ...[
              Text(
                'Institute: ${pass.studentInstitute}',
                style: const TextStyle(fontSize: 11.5, color: Color(0xFF2E7D32), fontWeight: FontWeight.w700),
              ),
            ],
            const SizedBox(height: 14),

            // Days left ring & dates & QR
            Row(
              children: [
                // Days left circular progress
                SizedBox(
                  width: 50,
                  height: 50,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: isExpired ? 0.0 : pass.progressRatio,
                        strokeWidth: 4,
                        backgroundColor: AppColors.surfaceSubtle,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isExpired ? Colors.grey : AppColors.primaryYellow,
                        ),
                      ),
                      Text(
                        isExpired ? '0' : '${pass.daysRemaining}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isExpired ? 'Expired' : '${pass.daysRemaining} days left',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: isExpired ? AppColors.accentTomato : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${DateFormat("d MMM yyyy").format(pass.startDate)} - ${DateFormat("d MMM yyyy").format(pass.endDate)}',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                // QR code preview
                QrImageView(
                  data: pass.qrData,
                  version: QrVersions.auto,
                  size: 54.0,
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: AppColors.borderLight),
            const SizedBox(height: 10),

            // Bottom line & Renew button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Show to conductor',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                ),
                if (isExpired || pass.isExpiringSoon)
                  TextButton.icon(
                    onPressed: widget.onApplyPass,
                    icon: const Icon(Icons.autorenew_rounded, size: 16, color: AppColors.accentTomato),
                    label: const Text(
                      'Renew Pass',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.accentTomato,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
