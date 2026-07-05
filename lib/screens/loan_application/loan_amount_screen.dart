import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/loan_application_data.dart';
import '../../services/me_send_service.dart';
import '../../utils/app_events.dart';
import '../../widgets/shared_widgets.dart';
import '../../widgets/loan/emi_preview_card.dart';
import 'otp_login_screen.dart';

class LoanAmountScreen extends StatefulWidget {
  const LoanAmountScreen({required this.loanType, super.key});
  final String loanType;

  @override
  State<LoanAmountScreen> createState() => _LoanAmountScreenState();
}

class _LoanAmountScreenState extends State<LoanAmountScreen> {
  double amount = 100000;
  int tenure = 12;
  bool _completed = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (!_completed) {
          MeSendService.instance.sendEvent(
            'loan_amount_page_exited',
            params: {'amount': amount.toInt(), 'tenure': tenure, 'success': 'no'},
          );
        }
      },
      child: Scaffold(
      appBar: AppBar(title: Text('Apply for ${widget.loanType}', style: AppTextStyles.h3)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _amountCard(),
            const Gap(12),
            _tenureCard(),
            const Gap(12),
            EmiPreviewCard(principal: amount, tenureMonths: tenure),
            const Gap(20),
            TealPillButton(
              label: 'Check Eligibility',
              onTap: () {
                MeSendService.instance.sendEvent(
                  'loan_check_eligibility_clicked',
                  params: {'amount': amount.toInt(), 'tenure': tenure, 'success': 'yes'},
                );
                _completed = true;
                final data = LoanApplicationData(
                  loanType: widget.loanType,
                  loanAmount: amount,
                  tenureMonths: tenure,
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => OtpLoginScreen(data: data)),
                );
              },
            ),
            const Gap(20),
          ],
        ),
      ),
    ));
  }

  Widget _amountCard() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Loan Amount', style: AppTextStyles.h3),
            const Gap(8),
            Text(AppFormatters.inr(amount), style: AppTextStyles.display),
            Slider(
              value: amount,
              min: 10000,
              max: 1000000,
              divisions: 198,
              onChanged: (value) {
                setState(() => amount = (value / 5000).round() * 5000);
                AppEvents.trackEvent(
                  'loan_amount__amount_changed',
                  params: {'amount': amount.toInt()},
                );
              },
              onChangeEnd: (_) => MeSendService.instance.sendEvent('loan_amount_slider_released'),
            ),
          ],
        ),
      );

  Widget _tenureCard() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tenure', style: AppTextStyles.h3),
            const Gap(10),
            Wrap(
              spacing: 8,
              children: [6, 12, 24, 36, 48].map((t) {
                final selected = t == tenure;
                return ChoiceChip(
                  label: Text('$t months'),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => tenure = t);
                    MeSendService.instance.sendEvent('loan_amount_tenure_chip_selected');
                    AppEvents.trackEvent(
                      'loan_amount__tenure_selected',
                      params: {'tenure': t},
                    );
                  },
                );
              }).toList(),
            ),
          ],
        ),
      );
}
