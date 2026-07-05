import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/loan_application_data.dart';
import '../../services/me_send_service.dart';
import '../../utils/app_events.dart';
import '../../widgets/shared_widgets.dart';
import '../../widgets/loan/otp_input_row.dart';
import 'basic_details_screen.dart';

class OtpLoginScreen extends StatefulWidget {
  const OtpLoginScreen({required this.data, super.key});
  final LoanApplicationData data;

  @override
  State<OtpLoginScreen> createState() => _OtpLoginScreenState();
}

class _OtpLoginScreenState extends State<OtpLoginScreen> {
  final mobileController = TextEditingController();
  String enteredOtp = '';
  bool otpSent = false;
  String otpError = '';
  int countdown = 30;
  Timer? timer;
  bool _completed = false;

  @override
  void dispose() {
    mobileController.dispose();
    timer?.cancel();
    super.dispose();
  }

  void startTimer() {
    timer?.cancel();
    setState(() => countdown = 30);
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (countdown == 0) {
        t.cancel();
      } else {
        setState(() => countdown--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (!_completed) {
          MeSendService.instance.sendEvent('loan_send_otp_page_exited', params: {'success': 'no'});
        }
      },
      child: Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.phonelink_lock, size: 86, color: AppColors.primaryTeal),
            const Gap(10),
            Text('Verify your mobile number', style: AppTextStyles.h2),
            const Gap(6),
            Text("We'll send you a 6-digit OTP", style: AppTextStyles.body2),
            const Gap(16),
            TextField(
              controller: mobileController,
              keyboardType: TextInputType.number,
              maxLength: 10,
              decoration: const InputDecoration(
                prefixText: '+91 ',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
            ),
            TealPillButton(
              label: 'Send OTP',
              onTap: () {
                if (mobileController.text.length != 10) {
                  MeSendService.instance.sendEvent('loan_send_otp_clicked', params: {'success': 'no'});
                  return;
                }
                MeSendService.instance.sendEvent('loan_send_otp_clicked', params: {'success': 'yes'});
                AppEvents.trackEvent('otp_login__send_otp_tapped', params: {'mobile': mobileController.text});
                setState(() => otpSent = true);
                startTimer();
              },
            ),
            if (otpSent) ...[
              const Gap(16),
              OtpInputRow(onChanged: (v) => enteredOtp = v),
              const Gap(6),
              Text('Demo OTP: 123456', style: AppTextStyles.caption),
              if (otpError.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(otpError, style: AppTextStyles.caption.copyWith(color: Colors.red)),
                ),
              const Gap(12),
              TealPillButton(
                label: 'Verify OTP',
                onTap: () {
                  AppEvents.trackEvent('otp_login__verify_tapped', params: {'entered': enteredOtp});
                  if (enteredOtp == '123456') {
                    MeSendService.instance.sendEvent('loan_verify_otp_clicked', params: {'success': 'yes'});
                    AppEvents.trackEvent('otp__verified_success');
                    setState(() => otpError = '');
                  } else {
                    MeSendService.instance.sendEvent('loan_verify_otp_clicked', params: {'success': 'no'});
                    AppEvents.trackEvent('otp__verified_failed');
                    setState(() => otpError = 'Invalid OTP. Use 123456 to proceed.');
                    return;
                  }
                  _completed = true;
                  final nextData = widget.data.copyWith(mobileNumber: mobileController.text);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => BasicDetailsScreen(data: nextData)),
                  );
                },
              ),
              const Gap(8),
              TextButton(
                onPressed: countdown == 0
                    ? () {
                        MeSendService.instance.sendEvent('loan_otp_resend_clicked');
                        AppEvents.trackEvent('otp_login__resend_tapped', params: {'mobile': mobileController.text});
                        startTimer();
                      }
                    : null,
                child: Text(
                  countdown == 0 ? 'Resend OTP' : 'Resend OTP in ${countdown}s',
                ),
              ),
            ],
          ],
        ),
      ),
    ));
  }
}
