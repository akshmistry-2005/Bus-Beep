import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import '../../core/constants/colors.dart';
import '../../core/widgets/ticket_shape.dart';
import '../../core/widgets/cartoon_bus.dart';
import '../../models/ticket.dart';

class TicketScreen extends StatefulWidget {
  final Ticket ticket;

  const TicketScreen({
    super.key,
    required this.ticket,
  });

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  bool _showQrCode = false;

  void _downloadTicket() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ticket ${widget.ticket.id} saved to your device! 📥'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _shareTicket() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing ticket link for Route ${widget.ticket.routeNumber} 🚌'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ticket = widget.ticket;
    final isCompleted = ticket.status == TicketStatus.completed;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Your E-Ticket'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Share Ticket',
            onPressed: _shareTicket,
          ),
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: 'Download Ticket',
            onPressed: _downloadTicket,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        child: Column(
          children: [
            // Status notice
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isCompleted
                    ? const Color(0xFFE8F5E9)
                    : AppColors.primaryYellow.withOpacity(0.25),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isCompleted ? const Color(0xFFA5D6A7) : AppColors.primaryYellow,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isCompleted ? Icons.check_circle_outline_rounded : Icons.verified_outlined,
                    size: 16,
                    color: isCompleted ? const Color(0xFF2E7D32) : const Color(0xFFB78103),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isCompleted
                        ? 'Trip Completed • Saved in History'
                        : 'Active Journey • Show to Conductor',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: isCompleted ? const Color(0xFF2E7D32) : const Color(0xFF795548),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Reference B Style Ticket Card (Rounded with side notches & dashed divider)
            TicketCard(
              notchRadius: 16,
              notchPositionFactor: 0.38,
              backgroundColor: Colors.white,
              borderColor: AppColors.borderLight,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Cartoon Bus Illustration Banner & Header
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryYellow,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'ROUTE ${ticket.routeNumber}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'City Bus Ticket',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                ticket.toStop,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Cartoon bus graphic on top right
                        CartoonBusSide(
                          width: 86,
                          height: 50,
                          isAc: ticket.isAc,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Dashed Divider line where side notches align
                    const DashedDivider(color: AppColors.borderLight, dashWidth: 7, dashGap: 5),
                    const SizedBox(height: 20),

                    // Details Grid (Section 5.6: Date, Time, From, To, Plate, Route, AC, Passengers, Fare, Seat)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildGridItem('DATE', DateFormat('d MMM yyyy').format(ticket.issuedAt)),
                        ),
                        Expanded(
                          child: _buildGridItem('TIME', DateFormat('h:mm a').format(ticket.issuedAt)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildGridItem('FROM', ticket.fromStop),
                        ),
                        Expanded(
                          child: _buildGridItem('TO', ticket.toStop),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildGridItem('BUS NUMBER', ticket.busPlateNumber),
                        ),
                        Expanded(
                          child: _buildGridItem('SERVICE', ticket.isAc ? 'AC Electric (EV)' : 'City Non-AC'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildGridItem('PASSENGERS', '${ticket.passengerCount} Adult${ticket.passengerCount > 1 ? "s" : ""}'),
                        ),
                        Expanded(
                          child: _buildGridItem('FARE PAID', '₹${ticket.farePaid}', isHighlight: true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Non-negotiable Rule 1: Seat field ALWAYS reads "No seat – first come, first served"
                    _buildGridItem('SEAT', ticket.seatText),
                    const SizedBox(height: 20),

                    const Divider(color: AppColors.borderLight, height: 1),
                    const SizedBox(height: 18),

                    // Passenger Name and Ticket ID
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'PASSENGER',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              ticket.passengerName,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'TICKET ID',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              ticket.id,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Barcode & QR Code Section (Reference B toggle / view)
                    Center(
                      child: Column(
                        children: [
                          if (_showQrCode) ...[
                            // Live QR Code
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.borderLight),
                              ),
                              child: QrImageView(
                                data: ticket.qrData,
                                version: QrVersions.auto,
                                size: 160.0,
                                eyeStyle: const QrEyeStyle(
                                  eyeShape: QrEyeShape.square,
                                  color: AppColors.textPrimary,
                                ),
                                dataModuleStyle: const QrDataModuleStyle(
                                  dataModuleShape: QrDataModuleShape.square,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Scan to verify conductor e-ticket',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ] else ...[
                            // Simulated Barcode
                            _buildBarcodeWidget(ticket.barcodeData),
                            const SizedBox(height: 6),
                            Text(
                              ticket.barcodeData,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 3,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Reference B Bottom Action Bar: Round Download Button + "Show QR Code" swipe/toggle control
                    Row(
                      children: [
                        // Round Download Button
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSubtle,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.download_rounded, color: AppColors.textPrimary),
                            onPressed: _downloadTicket,
                          ),
                        ),
                        const SizedBox(width: 14),
                        // Toggle QR code / Barcode Swipe Control
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() => _showQrCode = !_showQrCode);
                            },
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              height: 48,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                color: AppColors.primaryYellow,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _showQrCode ? Icons.view_column_rounded : Icons.qr_code_rounded,
                                    size: 20,
                                    color: AppColors.textPrimary,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    _showQrCode ? 'Show Barcode' : 'Show QR Code',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            const Text(
              'Show this to the conductor when asked.',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridItem(String label, String value, {bool isHighlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: isHighlight ? 16 : 13.5,
            fontWeight: isHighlight ? FontWeight.w900 : FontWeight.w800,
            color: isHighlight ? const Color(0xFF2E7D32) : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildBarcodeWidget(String data) {
    return Container(
      height: 48,
      width: 220,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(36, (i) {
          final isThick = (i % 3 == 0) || (i % 7 == 0);
          return Container(
            width: isThick ? 3.0 : 1.5,
            color: AppColors.textPrimary,
          );
        }),
      ),
    );
  }
}
