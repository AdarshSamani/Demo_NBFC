import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_text_styles.dart';
import '../../models/loan_application_data.dart';
import '../../services/me_send_service.dart';
import '../../utils/app_events.dart';
import '../../widgets/shared_widgets.dart';
import '../../widgets/loan/loan_step_indicator.dart';
import 'kyc_screen.dart';

class BasicDetailsScreen extends StatefulWidget {
  const BasicDetailsScreen({required this.data, super.key});
  final LoanApplicationData data;

  @override
  State<BasicDetailsScreen> createState() => _BasicDetailsScreenState();
}

class _BasicDetailsScreenState extends State<BasicDetailsScreen> {
  final nameController = TextEditingController();
  final panController = TextEditingController();
  final emailController = TextEditingController();
  DateTime? dob;
  String gender = 'Male';
  bool _completed = false;

  @override
  void dispose() {
    nameController.dispose();
    panController.dispose();
    emailController.dispose();
    super.dispose();
  }

  bool get _validPan => RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$').hasMatch(panController.text);
  bool get _isAdult {
    if (dob == null) return false;
    final today = DateTime.now();
    final age = today.year - dob!.year - ((today.month < dob!.month || (today.month == dob!.month && today.day < dob!.day)) ? 1 : 0);
    return age >= 18;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (!_completed) {
          MeSendService.instance.sendEvent('loan_personal_details_page_exited', params: {'success': 'no'});
        }
      },
      child: Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LoanStepIndicator(currentStep: 1, totalSteps: 5),
            const Gap(12),
            Text('Tell us about yourself', style: AppTextStyles.h2),
            const Gap(12),
            _fieldCard('Full Name', TextField(controller: nameController, decoration: _d('Enter full name'))),
            _fieldCard(
              'Date of Birth',
              InkWell(
                onTap: () async {
                  MeSendService.instance.sendEvent('loan_personal_dob_selector_tapped');
                  AppEvents.trackEvent('basic_details__dob_picker_opened', params: {'screen': 'basic_details'});
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(1950),
                    lastDate: DateTime.now(),
                    initialDate: DateTime(2000),
                  );
                  if (picked != null) setState(() => dob = picked);
                },
                child: InputDecorator(
                  decoration: _d('Select DOB'),
                  child: Text(dob == null ? 'Select DOB' : '${dob!.day}/${dob!.month}/${dob!.year}'),
                ),
              ),
            ),
            _fieldCard(
              'PAN Number',
              TextField(
                controller: panController,
                textCapitalization: TextCapitalization.characters,
                decoration: _d('ABCDE1234F'),
                onChanged: (_) => setState(() {}),
              ),
            ),
            _fieldCard('Email Address', TextField(controller: emailController, decoration: _d('Enter email'))),
            _fieldCard(
              'Gender',
              Wrap(
                spacing: 8,
                children: ['Male', 'Female', 'Other'].map((g) {
                  return ChoiceChip(
                    label: Text(g),
                    selected: gender == g,
                    onSelected: (_) {
                      setState(() => gender = g);
                      MeSendService.instance.sendEvent('loan_personal_gender_chip_selected');
                      AppEvents.trackEvent('basic_details__gender_selected', params: {'gender': g});
                    },
                  );
                }).toList(),
              ),
            ),
            const Gap(16),
            TealPillButton(
              label: 'Save & Continue',
              onTap: () {
                AppEvents.trackEvent(
                  'basic_details__continue_tapped',
                  params: {'pan_entered': _validPan, 'dob_entered': dob != null},
                );
                if (!_validPan || !_isAdult || nameController.text.isEmpty || emailController.text.isEmpty) {
                  MeSendService.instance.sendEvent(
                    'loan_personal_details_continue_clicked',
                    params: {'gender': gender, 'dob': dob?.toIso8601String() ?? '', 'success': 'no'},
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill valid details (18+, PAN format).')),
                  );
                  return;
                }
                MeSendService.instance.sendEvent(
                  'loan_personal_details_continue_clicked',
                  params: {'gender': gender, 'dob': dob?.toIso8601String() ?? '', 'success': 'yes'},
                );
                _completed = true;
                // TODO: Replace this local validation handoff with backend profile save API.
                final nextData = widget.data.copyWith(
                  fullName: nameController.text.trim(),
                  panNumber: panController.text.trim().toUpperCase(),
                  email: emailController.text.trim(),
                  dateOfBirth: dob,
                  gender: gender,
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => KycScreen(data: nextData)),
                );
              },
            ),
          ],
        ),
      ),
    ));
  }

  Widget _fieldCard(String title, Widget child) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w700)),
          const Gap(8),
          child,
        ]),
      );

  InputDecoration _d(String hint) => const InputDecoration(
        filled: true,
        fillColor: Color(0xFFF8F8F8),
        border: OutlineInputBorder(borderSide: BorderSide.none),
      ).copyWith(hintText: hint);
}
