import 'dart:math';

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/loan_application_data.dart';
import '../../services/me_send_service.dart';
import '../../utils/app_events.dart';
import '../../widgets/shared_widgets.dart';
import '../../widgets/loan/emi_preview_card.dart';
import 'loan_amount_screen.dart';
import 'loan_specific_details_screen.dart';

class LoanOfferScreen extends StatelessWidget {
  const LoanOfferScreen({required this.data, super.key});
  final LoanApplicationData data;

  @override
  Widget build(BuildContext context) {
    final emi = _emi(data.loanAmount, data.tenureMonths);
    final totalPayable = emi * data.tenureMonths;
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(height: 70, width: 70, decoration: const BoxDecoration(color: Color(0xFFE8F5E9), shape: BoxShape.circle), child: const Icon(Icons.check, color: AppColors.successGreen, size: 40))),
          const Gap(10),
          Text("Congratulations! You're eligible", style: AppTextStyles.h2),
          const Gap(12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.primaryTeal, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _row('Approved Amount', AppFormatters.inr(data.loanAmount), true),
              _row('Interest Rate', '18% p.a.', true),
              _row('EMI', '${AppFormatters.inr(emi)}/month', true),
              _row('Tenure', '${data.tenureMonths} months', true),
            ]),
          ),
          const Gap(12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(children: [
              _row('Processing Fee', '₹999', false),
              _row('Total Payable', AppFormatters.inr(totalPayable), false),
              _row('Disbursement', 'Within 24 hours', false),
            ]),
          ),
          const Gap(12),
          EmiPreviewCard(principal: data.loanAmount, tenureMonths: data.tenureMonths),
          const Gap(14),
          TealPillButton(
            label: 'Accept Offer',
            onTap: () {
              AppEvents.trackEvent('loan_offer__accept_tapped', params: {'amount': data.loanAmount.toInt()});
              MeSendService.instance.sendEvent('loan_offer_accept_clicked');
              // TODO: Replace with offer acceptance API.
              Navigator.push(context, MaterialPageRoute(builder: (_) => LoanSpecificDetailsScreen(data: data)));
            },
          ),
          const Gap(8),
          OutlinedPillButton(
            label: 'Modify Amount',
            onTap: () {
              AppEvents.trackEvent('loan_offer__modify_tapped', params: {'loan_type': data.loanType});
              MeSendService.instance.sendEvent('loan_offer_modify_amount_clicked');
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => LoanAmountScreen(loanType: data.loanType)),
                (route) => route.isFirst,
              );
            },
          ),
        ]),
      ),
    );
  }

  Widget _row(String key, String value, bool white) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Expanded(child: Text(key, style: AppTextStyles.body2.copyWith(color: white ? Colors.white70 : null))),
          Text(value, style: AppTextStyles.body1.copyWith(color: white ? Colors.white : null, fontWeight: FontWeight.w700)),
        ]),
      );

  double _emi(double p, int n) {
    const annual = 18;
    final r = annual / 12 / 100;
    final num = p * r * pow(1 + r, n);
    final den = pow(1 + r, n) - 1;
    return num / den;
  }
}
