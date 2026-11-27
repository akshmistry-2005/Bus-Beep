import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/fare_config.dart';
import '../../core/widgets/mascot.dart';
import '../../models/destination.dart';
import '../../data/destinations_data.dart';
import '../../providers/app_state.dart';

class ApplyPassScreen extends StatefulWidget {
  const ApplyPassScreen({super.key});

  @override
  State<ApplyPassScreen> createState() => _ApplyPassScreenState();
}

class _ApplyPassScreenState extends State<ApplyPassScreen> {
  int _currentStep = 0; // 0: Route, 1: Bus Type, 2: Duration & Date, 3: Details, 4: Review & Pay

  // Step 1: Route
  late Destination _from;
  late Destination _to;

  // Step 2: Bus Type
  bool _isAc = false;

  // Step 3: Duration & Start Date
  int _durationDays = 30; // 30, 45, 60, 90
  DateTime _startDate = DateTime.now();

  // Step 4: Details
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();

  // Step 5: Student Discount & Verification
  bool _isStudent = false;
  final TextEditingController _instituteCtrl = TextEditingController();
  bool _hasUploadedId = false;
  bool _isVerifyingId = false;
  bool _idVerified = false;

  @override
  void initState() {
    super.initState();
    _from = findDestinationById('manjalpur')!;
    _to = findDestinationById('railway_station')!;

    final appState = context.read<AppState>();
    _nameCtrl.text = appState.profile.name;
    _phoneCtrl.text = appState.profile.phone;
    _instituteCtrl.text = 'The Maharaja Sayajirao University of Baroda';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _instituteCtrl.dispose();
    super.dispose();
  }

  double _getRouteDistanceKm() {
    final dx = _from.latitude - _to.latitude;
    final dy = _from.longitude - _to.longitude;
    return (dx.abs() + dy.abs()) * 111.0;
  }

  int _calculateFinalPrice() {
    return FareConfig.calculatePassPrice(
      distanceKm: _getRouteDistanceKm(),
      isAc: _isAc,
      durationDays: _durationDays,
      isStudent: _isStudent && _idVerified,
    );
  }

  void _simulateIdUpload() async {
    setState(() {
      _hasUploadedId = true;
      _isVerifyingId = true;
    });

    // 1.5s simulated OCR / verification
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;

    setState(() {
      _isVerifyingId = false;
      _idVerified = true;
    });
  }

  void _submitAndPay() async {
    final finalPrice = _calculateFinalPrice();
    final appState = context.read<AppState>();

    // Show celebratory success
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              BusMascot(size: 90, expression: MascotExpression.celebrating),
              SizedBox(height: 18),
              Text(
                'Pass Issued Successfully! 🎉',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
              ),
              SizedBox(height: 8),
              Text(
                'Your digital city bus pass is now active and saved in My Passes.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 1800));

    await appState.applyPass(
      fromDestination: _from.name,
      toDestination: _to.name,
      isAc: _isAc,
      durationDays: _durationDays,
      startDate: _startDate,
      isStudent: _isStudent && _idVerified,
      studentInstitute: _isStudent && _idVerified ? _instituteCtrl.text : null,
      pricePaid: finalPrice,
    );

    if (!mounted) return;
    Navigator.pop(context); // Close dialog
    Navigator.pop(context); // Return from pass screen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Apply for Bus Pass'),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Stepper Progress Dots (Section 8.2)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final isDone = index < _currentStep;
                final isCurrent = index == _currentStep;
                return Row(
                  children: [
                    Container(
                      width: isCurrent ? 28 : 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? AppColors.primaryYellow
                            : isDone
                                ? const Color(0xFF2E7D32)
                                : AppColors.borderLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    if (index < 4)
                      Container(
                        width: 24,
                        height: 2.5,
                        color: index < _currentStep ? const Color(0xFF2E7D32) : AppColors.borderLight,
                      ),
                  ],
                );
              }),
            ),
          ),

          // Main Step Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: _buildCurrentStepContent(),
            ),
          ),

          // Sticky Bottom Navigation Buttons
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.borderLight)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Row(
                  children: [
                    if (_currentStep > 0)
                      Expanded(
                        flex: 4,
                        child: OutlinedButton(
                          onPressed: () => setState(() => _currentStep--),
                          child: const Text('Back'),
                        ),
                      ),
                    if (_currentStep > 0) const SizedBox(width: 12),
                    Expanded(
                      flex: 6,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_currentStep < 4) {
                            setState(() => _currentStep++);
                          } else {
                            _submitAndPay();
                          }
                        },
                        child: Text(_currentStep == 4 ? 'Pay ₹${_calculateFinalPrice()}' : 'Continue'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStep1Route();
      case 1:
        return _buildStep2BusType();
      case 2:
        return _buildStep3Duration();
      case 3:
        return _buildStep4Details();
      case 4:
        return _buildStep5ReviewAndPay();
      default:
        return const SizedBox.shrink();
    }
  }

  // Step 1: Route selection
  Widget _buildStep1Route() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Step 1: Choose Your Route',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        const Text(
          'Select your daily commute terminals in Vadodara.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 18),

        // Route Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            children: [
              _buildDestinationPicker(
                label: 'From (Commute Origin)',
                current: _from,
                onChanged: (d) => setState(() => _from = d),
              ),
              const Divider(height: 24, color: AppColors.borderLight),
              _buildDestinationPicker(
                label: 'To (Daily Destination)',
                current: _to,
                onChanged: (d) => setState(() => _to = d),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Route info badge
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: AppColors.accentTomato, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estimated Distance: ${(_getRouteDistanceKm()).toStringAsFixed(1)} km',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                    const Text(
                      'Served by Lines 1, 5, 27, 27A, 45B with 8-12 min frequencies',
                      style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDestinationPicker({
    required String label,
    required Destination current,
    required ValueChanged<Destination> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        DropdownButtonHideUnderline(
          child: DropdownButton<Destination>(
            isExpanded: true,
            value: current,
            items: vadodaraDestinations.map((d) {
              return DropdownMenuItem<Destination>(
                value: d,
                child: Text(
                  '${d.name} (${d.gujaratiName})',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) onChanged(val);
            },
          ),
        ),
      ],
    );
  }

  // Step 2: Bus Type
  Widget _buildStep2BusType() {
    final dist = _getRouteDistanceKm();
    final nonAcDaily = FareConfig.calculateFare(distanceKm: dist, isAc: false) * 2;
    final acDaily = FareConfig.calculateFare(distanceKm: dist, isAc: true) * 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Step 2: Choose Bus Service',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        const Text(
          'Select whether you want Non-AC or all-weather AC Electric buses.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 18),

        // Non-AC Option Card
        GestureDetector(
          onTap: () => setState(() => _isAc = false),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: !_isAc ? AppColors.primaryYellow.withOpacity(0.15) : AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: !_isAc ? AppColors.primaryYellow : AppColors.borderLight,
                width: !_isAc ? 2 : 1.2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFF3E0),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.directions_bus_rounded, color: Color(0xFFE65100), size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'City Non-AC / CNG Bus',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
                      ),
                      Text(
                        'Regular commute • ~₹$nonAcDaily round-trip',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Radio<bool>(
                  value: false,
                  groupValue: _isAc,
                  activeColor: AppColors.primaryYellow,
                  onChanged: (val) => setState(() => _isAc = false),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // AC Option Card
        GestureDetector(
          onTap: () => setState(() => _isAc = true),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _isAc ? AppColors.primaryYellow.withOpacity(0.15) : AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: _isAc ? AppColors.primaryYellow : AppColors.borderLight,
                width: _isAc ? 2 : 1.2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE3F2FD),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.ac_unit_rounded, color: Color(0xFF1976D2), size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'AC Electric (EV) Bus',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
                      ),
                      Text(
                        'Comfort cooling • ~₹$acDaily round-trip',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Radio<bool>(
                  value: true,
                  groupValue: _isAc,
                  activeColor: AppColors.primaryYellow,
                  onChanged: (val) => setState(() => _isAc = true),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Step 3: Duration & Date
  Widget _buildStep3Duration() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Step 3: Duration & Start Date',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        const Text(
          'Pass validity can be 30, 45, 60 or 90 days.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 18),

        // Duration Options (30, 45, 60, 90)
        Row(
          children: [30, 45, 60, 90].map((days) {
            final isSelected = _durationDays == days;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _durationDays = days),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryYellow : AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppColors.primaryYellow : AppColors.borderLight,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$days',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Text(
                        'Days',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),

        // Start Date picker
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Start Date', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('d MMMM yyyy').format(_startDate),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _startDate,
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 7)),
                  );
                  if (picked != null) setState(() => _startDate = picked);
                },
                icon: const Icon(Icons.edit_calendar_rounded, size: 16),
                label: const Text('Change Date'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Step 4: Your Details
  Widget _buildStep4Details() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Step 4: Passenger Information',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        const Text(
          'This name and phone will appear on your digital pass.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 18),

        TextField(
          controller: _nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Full Name',
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
        ),
        const SizedBox(height: 14),

        TextField(
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Mobile Number',
            prefixIcon: Icon(Icons.phone_outlined),
          ),
        ),
      ],
    );
  }

  // Step 5: Review & Pay (Student discount + ID upload)
  Widget _buildStep5ReviewAndPay() {
    final dist = _getRouteDistanceKm();
    final single = FareConfig.calculateFare(distanceKm: dist, isAc: _isAc);
    final daily = single * 2;
    final totalDaysPrice = daily * (_durationDays * 0.8).round();
    final finalPrice = _calculateFinalPrice();
    final discountAmount = totalDaysPrice - finalPrice;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Step 5: Review & Concession',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 16),

        // Price breakdown container
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            children: [
              _buildPriceRow('Route', '${_from.name} ↔ ${_to.name}'),
              _buildPriceRow('Duration', '$_durationDays Days (${_isAc ? "AC" : "Non-AC"})'),
              _buildPriceRow('Standard Commute', '₹$totalDaysPrice'),
              if (discountAmount > 0)
                _buildPriceRow('Pass Discount', '-₹$discountAmount', isGreen: true),
              const Divider(height: 20, color: AppColors.borderLight),
              _buildPriceRow('Final Payable', '₹$finalPrice', isBold: true),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Student Concession Checkbox (Section 8.2 & 12.11)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _isStudent ? const Color(0xFF81C784) : AppColors.borderLight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: _isStudent,
                    activeColor: const Color(0xFF2E7D32),
                    onChanged: (val) {
                      setState(() {
                        _isStudent = val ?? false;
                        if (!_isStudent) {
                          _idVerified = false;
                          _hasUploadedId = false;
                        }
                      });
                    },
                  ),
                  const Expanded(
                    child: Text(
                      'I\'m a student (apply 50% concession)',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),

              if (_isStudent) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _instituteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'College / Institute Name',
                    hintText: 'e.g. MS University Vadodara',
                  ),
                ),
                const SizedBox(height: 12),

                // Upload student ID button / verification
                if (!_hasUploadedId)
                  ElevatedButton.icon(
                    onPressed: _simulateIdUpload,
                    icon: const Icon(Icons.upload_file_rounded),
                    label: const Text('Upload Student ID Card'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.borderLight),
                    ),
                  )
                else if (_isVerifyingId)
                  Container(
                    padding: const EdgeInsets.all(12),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                        SizedBox(width: 12),
                        Text('Verifying student credentials...', style: TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  )
                else if (_idVerified)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.verified_rounded, color: Color(0xFF2E7D32), size: 22),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Student Verified ✓ (50% concession applied)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1B5E20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isGreen = false, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isBold ? 15 : 13,
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w600,
              color: isBold ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 17 : 13,
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
              color: isGreen ? const Color(0xFF2E7D32) : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
