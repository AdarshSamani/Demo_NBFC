import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_text_styles.dart';
import '../../models/loan_application_data.dart';
import '../../services/me_send_service.dart';
import '../../utils/app_events.dart';
import '../../widgets/shared_widgets.dart';
import 'success_screen.dart';

class AgreementScreen extends StatefulWidget {
  const AgreementScreen({required this.data, super.key});
  final LoanApplicationData data;

  @override
  State<AgreementScreen> createState() => _AgreementScreenState();
}

class _AgreementScreenState extends State<AgreementScreen> {
  bool agreed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Loan Agreement', style: AppTextStyles.h3)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  'FinFlow Agreement\n\n'
                  '${List.filled(18, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Integer in dapibus erat. Sed ultrices, magna at tincidunt iaculis, odio massa suscipit sapien, non luctus velit justo nec nisi.').join('\n\n')}',
                  style: AppTextStyles.body2,
                ),
              ),
            ),
            Row(
              children: [
                Checkbox(
                  value: agreed,
                  onChanged: (value) {
                    setState(() => agreed = value ?? false);
                    AppEvents.trackEvent('agreement__terms_checked', params: {'checked': agreed});
                  MeSendService.instance.sendEvent('loan_agreement_terms_toggled', params: {'checked': agreed});
                  },
                ),
                const Expanded(child: Text('I have read and agree to the Terms & Conditions')),
              ],
            ),
            TealPillButton(
              label: 'e-Sign & Submit',
              onTap: agreed
                  ? () {
                      AppEvents.trackEvent('agreement__esign_tapped', params: {'loan_type': widget.data.loanType});
                      MeSendService.instance.sendEvent('loan_agreement_esign_clicked');
                      _showConfirmSheet(context);
                    }
                  : null,
            ),
            const Gap(8),
          ],
        ),
      ),
    );
  }

  void _showConfirmSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Confirm e-Signature', style: AppTextStyles.h3),
            const Gap(12),
            TealPillButton(
              label: 'Confirm',
              onTap: () {
                AppEvents.trackEvent('agreement__esign_confirmed', params: {'confirm': true});
                MeSendService.instance.sendEvent('loan_agreement_esign_confirmed', params: {'success': 'yes'});
                // TODO: Replace with e-sign + final submit API.
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SuccessScreen(data: widget.data)),
                );
              },
            ),
            const Gap(8),
          ]),
        );
      },
    );
  }
}
