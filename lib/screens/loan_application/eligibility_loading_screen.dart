import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/loan_application_data.dart';
import '../../utils/app_events.dart';
import 'loan_offer_screen.dart';

class EligibilityLoadingScreen extends StatefulWidget {
  const EligibilityLoadingScreen({required this.data, super.key});
  final LoanApplicationData data;

  @override
  State<EligibilityLoadingScreen> createState() => _EligibilityLoadingScreenState();
}

class _EligibilityLoadingScreenState extends State<EligibilityLoadingScreen> {
  final messages = const [
    'Verifying your details…',
    'Checking credit score…',
    'Analysing income…',
    'Preparing your offer…',
  ];
  int idx = 0;
  Timer? cyclingTimer;

  @override
  void initState() {
    super.initState();
    AppEvents.trackEvent('eligibility__loading_started', params: {'loan_type': widget.data.loanType});
    cyclingTimer = Timer.periodic(const Duration(milliseconds: 1500), (_) {
      if (!mounted) return;
      setState(() => idx = (idx + 1) % messages.length);
    });
    Future.delayed(const Duration(seconds: 5), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoanOfferScreen(data: widget.data)),
      );
    });
  }

  @override
  void dispose() {
    cyclingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(
            height: 72,
            width: 72,
            child: CircularProgressIndicator(strokeWidth: 6, color: AppColors.primaryTeal),
          ),
          const SizedBox(height: 18),
          Text(messages[idx], style: AppTextStyles.h3),
        ]),
      ),
    );
  }
}
