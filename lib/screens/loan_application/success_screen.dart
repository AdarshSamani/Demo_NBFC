import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../main_shell.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/loan_application_data.dart';
import '../../services/me_send_service.dart';
import '../../utils/app_events.dart';
import '../../widgets/shared_widgets.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({required this.data, super.key});
  final LoanApplicationData data;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                height: 110,
                width: 110,
                decoration: const BoxDecoration(color: Color(0xFFE8F5E9), shape: BoxShape.circle),
                child: const Icon(Icons.check_circle, color: AppColors.successGreen, size: 78),
              ),
              const Gap(16),
              Text('Loan Application Submitted! 🎉', style: AppTextStyles.h2, textAlign: TextAlign.center),
              const Gap(8),
              Text(
                'Your loan of ${AppFormatters.inr(data.loanAmount)} is under review. Disbursement within 24 hours.',
                style: AppTextStyles.body2,
                textAlign: TextAlign.center,
              ),
              const Gap(16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: Text('Ref: FINFLOW2025XXXXXX', style: AppTextStyles.body1, textAlign: TextAlign.center),
              ),
              const Gap(16),
              TealPillButton(
                label: 'Track Application',
                onTap: () {
                  MeSendService.instance.sendEvent('loan_success_track_application_clicked');
                  AppEvents.trackEvent('success__track_tapped', params: {'ref': 'FINFLOW2025XXXXXX'});
                },
              ),
              const Gap(8),
              OutlinedPillButton(
                label: 'Download Agreement PDF',
                onTap: () {
                  MeSendService.instance.sendEvent('loan_success_download_agreement_clicked');
                  AppEvents.trackEvent('success__download_pdf_tapped', params: {'format': 'pdf'});
                },
              ),
              const Gap(8),
              OutlinedPillButton(
                label: 'Back to Home',
                onTap: () {
                  MeSendService.instance.sendEvent('loan_success_back_to_home_clicked');
                  AppEvents.trackEvent('success__back_home_tapped', params: {'destination': 'home'});
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const MainShell()),
                    (_) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
