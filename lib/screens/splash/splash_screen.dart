import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../core/widgets/mascot.dart';
import '../../providers/app_state.dart';
import '../onboarding/onboarding_screen.dart';
import '../main_nav_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const List<String> funFacts = [
    'Bus of the Day: Route 27A connects Manjalpur to Railway Station via Alkapuri!',
    'Vadodara was one of the first cities in Gujarat to introduce silent AC Electric buses.',
    'Over 50,000 students travel on concessional passes across Baroda every month.',
    'Did you know? Vadodara Central Bus Station (CBS) is shaped like a banyan tree!',
  ];

  late String _funFact;

  @override
  void initState() {
    super.initState();
    _funFact = funFacts[Random().nextInt(funFacts.length)];
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    await Future.delayed(const Duration(milliseconds: 2400));
    if (!mounted) return;

    final appState = context.read<AppState>();
    final isDone = appState.storage.isOnboardingComplete;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => isDone ? const MainNavScreen() : const OnboardingScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),
              // Mascot Bus with Bobbing Animation
              const BusMascot(
                size: 140,
                expression: MascotExpression.happy,
              ),
              const SizedBox(height: 24),

              // Title
              const Text(
                'Vadodara Bus Buddy',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Live Tracker & Smart City Companion',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),

              const Spacer(flex: 2),

              // Bus of the day fun fact (Section 14)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_outline_rounded, color: AppColors.primaryYellow, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _funFact,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
