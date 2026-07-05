import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_text_styles.dart';
import '../../models/loan_application_data.dart';
import '../../services/me_send_service.dart';
import '../../utils/app_events.dart';
import '../../widgets/shared_widgets.dart';
import '../../widgets/loan/loan_step_indicator.dart';
import 'bank_details_screen.dart';

class EmploymentScreen extends StatefulWidget {
  const EmploymentScreen({required this.data, super.key});
  final LoanApplicationData data;

  @override
  State<EmploymentScreen> createState() => _EmploymentScreenState();
}

class _EmploymentScreenState extends State<EmploymentScreen> {
  String employmentType = 'Salaried';
  final companyName = TextEditingController();
  final monthlySalary = TextEditingController();
  final workEmail = TextEditingController();
  final businessName = TextEditingController();
  final annualTurnover = TextEditingController();
  String yearsInBusiness = '1-3';
  bool _completed = false;

  @override
  void dispose() {
    companyName.dispose();
    monthlySalary.dispose();
    workEmail.dispose();
    businessName.dispose();
    annualTurnover.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (!_completed) {
          MeSendService.instance.sendEvent('loan_employment_page_exited', params: {'success': 'no'});
        }
      },
      child: Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const LoanStepIndicator(currentStep: 3, totalSteps: 5),
          const Gap(12),
          Text('Employment & Income', style: AppTextStyles.h2),
          const Gap(12),
          Wrap(
            spacing: 8,
            children: ['Salaried', 'Self-Employed', 'Business'].map((e) {
              return ChoiceChip(
                label: Text(e),
                selected: employmentType == e,
                onSelected: (_) {
                  setState(() => employmentType = e);
                  MeSendService.instance.sendEvent('loan_employment_type_chip_selected');
                  AppEvents.trackEvent('employment__type_selected', params: {'type': e});
                },
              );
            }).toList(),
          ),
          const Gap(12),
          if (employmentType == 'Salaried') ...[
            _field('Company Name', companyName),
            _field('Monthly Salary', monthlySalary, numeric: true),
            _field('Work Email', workEmail),
          ] else ...[
            _field('Business Name', businessName),
            _field('Annual Turnover', annualTurnover, numeric: true),
            DropdownButtonFormField<String>(
              initialValue: yearsInBusiness,
              items: const ['<1', '1-3', '3-5', '5+']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) {
                yearsInBusiness = v ?? '1-3';
                MeSendService.instance.sendEvent('loan_employment_years_in_business_selected');
                AppEvents.trackEvent('employment__years_selected', params: {'years': yearsInBusiness});
              },
              decoration: const InputDecoration(
                labelText: 'Years in Business',
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ],
          const Gap(20),
          TealPillButton(
            label: 'Continue',
            onTap: () {
              AppEvents.trackEvent('employment__continue_tapped', params: {'employment_type': employmentType});
              final salaryValue = employmentType == 'Salaried' ? monthlySalary.text : annualTurnover.text;
              if (employmentType == 'Salaried' && (companyName.text.isEmpty || monthlySalary.text.isEmpty || workEmail.text.isEmpty)) {
                MeSendService.instance.sendEvent(
                  'loan_employment_continue_clicked',
                  params: {'employment_type': employmentType, 'salary': salaryValue, 'success': 'no'},
                );
                return;
              }
              if (employmentType != 'Salaried' && (businessName.text.isEmpty || annualTurnover.text.isEmpty)) {
                MeSendService.instance.sendEvent(
                  'loan_employment_continue_clicked',
                  params: {'employment_type': employmentType, 'salary': salaryValue, 'success': 'no'},
                );
                return;
              }
              MeSendService.instance.sendEvent(
                'loan_employment_continue_clicked',
                params: {'employment_type': employmentType, 'salary': salaryValue, 'success': 'yes'},
              );
              _completed = true;
              // TODO: Replace with employment detail submission API.
              final next = widget.data.copyWith(
                employmentType: employmentType,
                companyName: companyName.text,
                monthlySalary: monthlySalary.text,
                workEmail: workEmail.text,
                businessName: businessName.text,
                annualTurnover: annualTurnover.text,
                yearsInBusiness: yearsInBusiness,
              );
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BankDetailsScreen(data: next)),
              );
            },
          ),
        ]),
      ),
    ));
  }

  Widget _field(String label, TextEditingController c, {bool numeric = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          keyboardType: numeric ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(labelText: label, filled: true, fillColor: Colors.white),
        ),
      );
}
