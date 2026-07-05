import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/loan_application_data.dart';
import '../../services/me_send_service.dart';
import '../../utils/app_events.dart';
import '../../widgets/shared_widgets.dart';
import '../../widgets/loan/loan_step_indicator.dart';
import '../../widgets/loan/loan_summary_card.dart';
import 'agreement_screen.dart';
import 'bank_details_screen.dart';
import 'basic_details_screen.dart';
import 'employment_screen.dart';
import 'loan_amount_screen.dart';
import 'loan_specific_details_screen.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({required this.data, super.key});
  final LoanApplicationData data;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Review Your Application', style: AppTextStyles.h3)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const LoanStepIndicator(currentStep: 5, totalSteps: 5),
          const Gap(12),
          LoanSummaryCard(
            title: 'Loan Details',
            onEdit: () => _goEdit(context, 'loan_details', LoanAmountScreen(loanType: data.loanType)),
            rows: {
              'Type': data.loanType,
              'Amount': AppFormatters.inr(data.loanAmount),
              'Tenure': '${data.tenureMonths} months',
            },
          ),
          const Gap(10),
          LoanSummaryCard(
            title: 'Personal Details',
            onEdit: () => _goEdit(context, 'personal_details', BasicDetailsScreen(data: data)),
            rows: {
              'Name': data.fullName,
              'DOB': data.dateOfBirth == null ? '-' : AppFormatters.dayMonthYear(data.dateOfBirth!),
              'PAN': data.panNumber,
              'Email': data.email,
            },
          ),
          const Gap(10),
          LoanSummaryCard(
            title: 'KYC Status',
            rows: {
              'PAN': data.panVerified ? 'Verified' : 'Pending',
              'Aadhaar': data.aadhaarVerified ? 'Verified' : 'Pending',
              'Selfie': data.selfieVerified ? 'Verified' : 'Pending',
            },
          ),
          const Gap(10),
          LoanSummaryCard(
            title: 'Employment',
            onEdit: () => _goEdit(context, 'employment', EmploymentScreen(data: data)),
            rows: {
              'Type': data.employmentType,
              'Income': data.monthlySalary.isEmpty ? data.annualTurnover : data.monthlySalary,
            },
          ),
          const Gap(10),
          LoanSummaryCard(
            title: 'Bank Details',
            onEdit: () => _goEdit(context, 'bank_details', BankDetailsScreen(data: data)),
            rows: {
              'Account': _maskedAccount(data.accountNumber),
              'Bank': data.bankName,
            },
          ),
          const Gap(10),
          LoanSummaryCard(
            title: 'Loan-specific details',
            onEdit: () => _goEdit(context, 'loan_specific', LoanSpecificDetailsScreen(data: data)),
            rows: {
              'Purpose': data.loanPurpose.isEmpty ? '-' : data.loanPurpose,
              'Vehicle Brand': data.vehicleBrand.isEmpty ? '-' : data.vehicleBrand,
              'Repair Purpose': data.repairPurpose.isEmpty ? '-' : data.repairPurpose,
            },
          ),
          const Gap(16),
          TealPillButton(
            label: 'Confirm & Proceed to Agreement',
            onTap: () {
              AppEvents.trackEvent('review__confirm_tapped', params: {'loan_type': data.loanType});
              MeSendService.instance.sendEvent('loan_review_confirm_clicked', params: {'success': 'yes'});
              // TODO: Replace with review confirmation API.
              Navigator.push(context, MaterialPageRoute(builder: (_) => AgreementScreen(data: data)));
            },
          ),
          const Gap(12),
        ]),
      ),
    );
  }

  void _goEdit(BuildContext context, String section, Widget screen) {
    AppEvents.trackEvent('review__edit_section_tapped', params: {'section': section});
    MeSendService.instance.sendEvent('loan_review_edit_section_clicked', params: {'section': section});
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  String _maskedAccount(String accountNumber) {
    if (accountNumber.isEmpty) return '-';
    if (accountNumber.length <= 4) return '****$accountNumber';
    return '****${accountNumber.substring(accountNumber.length - 4)}';
  }
}
