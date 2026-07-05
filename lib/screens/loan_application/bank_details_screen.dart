import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_text_styles.dart';
import '../../models/loan_application_data.dart';
import '../../services/me_send_service.dart';
import '../../utils/app_events.dart';
import '../../widgets/shared_widgets.dart';
import '../../widgets/loan/loan_step_indicator.dart';
import 'eligibility_loading_screen.dart';

class BankDetailsScreen extends StatefulWidget {
  const BankDetailsScreen({required this.data, super.key});
  final LoanApplicationData data;

  @override
  State<BankDetailsScreen> createState() => _BankDetailsScreenState();
}

class _BankDetailsScreenState extends State<BankDetailsScreen> with SingleTickerProviderStateMixin {
  late TabController tabController;
  final account = TextEditingController();
  final reAccount = TextEditingController();
  final ifsc = TextEditingController();
  String bankName = '';
  String accountType = 'Savings';
  String statementFile = '';
  bool _ifscLookupEventSent = false;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    account.dispose();
    reAccount.dispose();
    ifsc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LoanStepIndicator(currentStep: 4, totalSteps: 5),
            const Gap(12),
            Text('Bank Details', style: AppTextStyles.h2),
            const Gap(10),
            TabBar(
              controller: tabController,
              onTap: (i) {
                MeSendService.instance.sendEvent(
                  i == 0 ? 'loan_bank_manual_tab_clicked' : 'loan_bank_upload_tab_clicked',
                );
              },
              tabs: const [Tab(text: 'Enter Bank Details'), Tab(text: 'Upload Statement')],
            ),
            const Gap(12),
            SizedBox(
              height: 330,
              child: TabBarView(
                controller: tabController,
                children: [_manualTab(), _uploadTab()],
              ),
            ),
            const Gap(14),
            TealPillButton(
              label: 'Submit',
              onTap: () {
                final method = tabController.index == 0 ? 'manual' : 'upload';
                AppEvents.trackEvent('bank__submit_tapped', params: {'method': method});
                if (method == 'manual' && (account.text.isEmpty || reAccount.text != account.text || ifsc.text.isEmpty)) {
                  MeSendService.instance.sendEvent('loan_bank_details_submit_clicked', params: {'success': 'no'});
                  return;
                }
                if (method == 'upload' && statementFile.isEmpty) {
                  MeSendService.instance.sendEvent('loan_bank_details_submit_clicked', params: {'success': 'no'});
                  return;
                }
                MeSendService.instance.sendEvent('loan_bank_details_submit_clicked', params: {'success': 'yes'});
                // TODO: Replace with bank verification / statement upload API.
                final next = widget.data.copyWith(
                  accountNumber: account.text,
                  ifscCode: ifsc.text,
                  bankName: bankName,
                  accountType: accountType,
                  statementFileName: statementFile,
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EligibilityLoadingScreen(data: next)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _manualTab() => SingleChildScrollView(
        child: Column(
          children: [
            _field('Account Number', account, true),
            _field('Re-enter Account Number', reAccount, true),
            TextField(
              controller: ifsc,
              decoration: const InputDecoration(labelText: 'IFSC Code', filled: true, fillColor: Colors.white),
              onChanged: (v) {
                if (v.length >= 5) {
                  if (!_ifscLookupEventSent) {
                    _ifscLookupEventSent = true;
                    MeSendService.instance.sendEvent('loan_bank_ifsc_lookup_triggered');
                  }
                  setState(() => bankName = 'FinFlow Bank');
                  AppEvents.trackEvent('bank__ifsc_changed', params: {'ifsc': v});
                }
              },
            ),
            const Gap(8),
            InputDecorator(
              decoration: const InputDecoration(labelText: 'Bank Name', filled: true, fillColor: Colors.white),
              child: Text(bankName.isEmpty ? 'Auto-filled from IFSC' : bankName),
            ),
            const Gap(8),
            DropdownButtonFormField<String>(
              initialValue: accountType,
              items: const ['Savings', 'Current'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) {
                accountType = v ?? 'Savings';
                MeSendService.instance.sendEvent('loan_bank_account_type_selected');
                AppEvents.trackEvent('bank__account_type_selected', params: {'type': accountType});
              },
              decoration: const InputDecoration(labelText: 'Account Type', filled: true, fillColor: Colors.white),
            ),
          ],
        ),
      );

  Widget _uploadTab() => Column(
        children: [
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.upload_file, size: 40),
              const Gap(8),
              Text(statementFile.isEmpty ? 'Tap below to upload statement' : statementFile),
            ]),
          ),
          const Gap(10),
          OutlinedPillButton(
            label: 'Upload PDF Statement',
            onTap: () {
              MeSendService.instance.sendEvent('loan_bank_statement_upload_clicked');
              AppEvents.trackEvent('bank__statement_upload_tapped', params: {'source': 'mock_picker'});
              setState(() => statementFile = 'statement_april_2025.pdf');
            },
          ),
        ],
      );

  Widget _field(String label, TextEditingController c, bool numeric) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          controller: c,
          keyboardType: numeric ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(labelText: label, filled: true, fillColor: Colors.white),
        ),
      );
}
