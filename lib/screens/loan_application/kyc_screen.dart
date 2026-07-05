import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_text_styles.dart';
import '../../models/loan_application_data.dart';
import '../../services/me_send_service.dart';
import '../../utils/app_events.dart';
import '../../widgets/shared_widgets.dart';
import '../../widgets/loan/kyc_status_chip.dart';
import '../../widgets/loan/loan_step_indicator.dart';
import 'employment_screen.dart';

class KycScreen extends StatefulWidget {
  const KycScreen({required this.data, super.key});
  final LoanApplicationData data;

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  bool panVerified = false;
  bool aadhaarVerified = false;
  bool selfieVerified = false;
  bool panLoading = false;
  bool selfieLoading = false;
  final aadhaarController = TextEditingController();
  final aadhaarOtpController = TextEditingController();
  bool showAadhaarOtp = false;
  String aadhaarOtpError = '';
  bool _completed = false;

  @override
  void dispose() {
    aadhaarController.dispose();
    aadhaarOtpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canProceed = panVerified && aadhaarVerified && selfieVerified;
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (!_completed) {
          MeSendService.instance.sendEvent('loan_kyc_page_exited', params: {'success': 'no'});
        }
      },
      child: Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LoanStepIndicator(currentStep: 2, totalSteps: 5),
            const Gap(12),
            Text('KYC Verification', style: AppTextStyles.h2),
            const Gap(12),
            _panCard(),
            const Gap(10),
            _aadhaarCard(),
            const Gap(10),
            _selfieCard(),
            const Gap(20),
            TealPillButton(
              label: 'Proceed',
              onTap: canProceed
                  ? () {
                      AppEvents.trackEvent('kyc__proceed_tapped', params: {'verified': true});
                      MeSendService.instance.sendEvent('loan_kyc_proceed_clicked', params: {'success': 'yes'});
                      _completed = true;
                      // TODO: Replace with KYC completion API call.
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EmploymentScreen(
                            data: widget.data.copyWith(
                              panVerified: true,
                              aadhaarNumber: aadhaarController.text,
                              aadhaarVerified: true,
                              selfieVerified: true,
                            ),
                          ),
                        ),
                      );
                    }
                  : null,
            ),
          ],
        ),
      ),
    ));
  }

  Widget _panCard() => _card(
        title: 'PAN Verification',
        status: panVerified ? 'Verified' : 'Pending',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PAN: ${widget.data.panNumber}'),
            const Gap(8),
            TextButton(
              onPressed: panLoading
                  ? null
                  : () {
                      MeSendService.instance.sendEvent('loan_kyc_pan_verify_button_clicked');
                      AppEvents.trackEvent('kyc__pan_verify_tapped', params: {'pan': widget.data.panNumber});
                      setState(() => panLoading = true);
                      Timer(const Duration(milliseconds: 1500), () {
                        if (!mounted) return;
                        setState(() {
                          panLoading = false;
                          panVerified = true;
                        });
                        MeSendService.instance.sendEvent('loan_pan_verify_clicked', params: {'success': 'yes'});
                      });
                    },
              child: panLoading ? const CircularProgressIndicator() : const Text('Verify PAN'),
            ),
          ],
        ),
      );

  Widget _aadhaarCard() => _card(
        title: 'Aadhaar Verification',
        status: aadhaarVerified ? 'Verified' : 'Pending',
        child: Column(
          children: [
            TextField(
              controller: aadhaarController,
              maxLength: 12,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Enter Aadhaar Number',
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            TextButton(
              onPressed: () {
                AppEvents.trackEvent('kyc__aadhaar_otp_tapped', params: {'aadhaar_length': aadhaarController.text.length});
                if (aadhaarController.text.length != 12) {
                  MeSendService.instance.sendEvent('loan_aadhaar_otp_send_clicked', params: {'success': 'no'});
                  return;
                }
                MeSendService.instance.sendEvent('loan_aadhaar_otp_send_clicked', params: {'success': 'yes'});
                setState(() => showAadhaarOtp = true);
              },
              child: const Text('Send Aadhaar OTP'),
            ),
            if (showAadhaarOtp) ...[
              TextField(
                controller: aadhaarOtpController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Enter OTP'),
              ),
              const Gap(4),
              Text('Demo OTP: 123456', style: AppTextStyles.caption),
              if (aadhaarOtpError.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(aadhaarOtpError, style: AppTextStyles.caption.copyWith(color: Colors.red)),
                ),
              TextButton(
                onPressed: () {
                  if (aadhaarOtpController.text == '123456') {
                    AppEvents.trackEvent('otp__verified_success');
                    AppEvents.trackEvent('kyc__aadhaar_verified', params: {'otp': aadhaarOtpController.text});
                    MeSendService.instance.sendEvent('loan_aadhaar_verify_clicked', params: {'success': 'yes'});
                    setState(() {
                      aadhaarOtpError = '';
                      aadhaarVerified = true;
                    });
                  } else {
                    AppEvents.trackEvent('otp__verified_failed');
                    MeSendService.instance.sendEvent('loan_aadhaar_verify_clicked', params: {'success': 'no'});
                    setState(() {
                      aadhaarVerified = false;
                      aadhaarOtpError = 'Invalid OTP. Use 123456 to proceed.';
                    });
                  }
                },
                child: const Text('Verify'),
              ),
            ],
          ],
        ),
      );

  Widget _selfieCard() => _card(
        title: 'Selfie / Photo ID',
        status: selfieVerified ? 'Verified' : 'Pending',
        child: Column(
          children: [
            Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.camera_alt_outlined),
            ),
            const Gap(8),
            TextButton(
              onPressed: selfieLoading
                  ? null
                  : () {
                      MeSendService.instance.sendEvent('loan_kyc_photo_id_button_clicked');
                      AppEvents.trackEvent('kyc__selfie_tapped', params: {'action': 'upload'});
                      setState(() => selfieLoading = true);
                      Timer(const Duration(milliseconds: 1500), () {
                        if (!mounted) return;
                        setState(() {
                          selfieLoading = false;
                          selfieVerified = true;
                        });
                        MeSendService.instance.sendEvent('loan_photo_id_verify_clicked', params: {'success': 'yes'});
                      });
                    },
              child: selfieLoading ? const CircularProgressIndicator() : const Text('Take Selfie'),
            ),
          ],
        ),
      );

  Widget _card({required String title, required String status, required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w700))),
              KycStatusChip(status: status),
            ],
          ),
          const Gap(8),
          child,
        ]),
      );
}
