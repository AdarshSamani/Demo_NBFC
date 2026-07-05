import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../utils/app_events.dart';
import '../widgets/shared_widgets.dart';

class ReferScreen extends StatelessWidget {
  const ReferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Refer a Friend', style: AppTextStyles.h3)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _hero(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('How it works', style: AppTextStyles.h2),
                  const Gap(10),
                  _stepCard(1, Icons.share, 'Share your referral code'),
                  const Gap(8),
                  _stepCard(2, Icons.account_balance, 'Friend applies for a loan'),
                  const Gap(8),
                  _stepCard(3, Icons.currency_rupee, 'You earn ₹500 reward'),
                  const Gap(14),
                  _codeCard(context),
                  const Gap(14),
                  Text('Share via', style: AppTextStyles.h3),
                  const Gap(8),
                  Row(
                    children: [
                      _shareIcon(Icons.chat, Colors.green, 'refer__share_whatsapp'),
                      const Gap(10),
                      _shareIcon(Icons.sms, Colors.blue, 'refer__share_sms'),
                      const Gap(10),
                      _shareIcon(Icons.more_horiz, Colors.grey.shade700, 'refer__share_more'),
                    ],
                  ),
                  const Gap(12),
                  TealPillButton(
                    label: 'Share & Earn',
                    onTap: () => AppEvents.trackEventAndOpen('refer__share_earn_tapped'),
                  ),
                  const Gap(16),
                  Text('My Referrals', style: AppTextStyles.h2),
                  const Gap(8),
                  _referralRow('Amit S.', 'Applied', '₹500 Pending', '14 Apr 2025', AppColors.accentOrange),
                  _referralRow('Priya M.', 'Approved', '₹500 Earned ✅', '10 Apr 2025', AppColors.successGreen),
                  _referralRow('Rahul K.', 'Pending', '—', '8 Apr 2025', AppColors.textSecondary),
                  const Gap(14),
                  Center(
                    child: InkWell(
                      onTap: () => AppEvents.trackEventAndOpen('refer__terms_tapped'),
                      child: Text(
                        'Terms & Conditions apply',
                        style: AppTextStyles.body2.copyWith(color: AppColors.primaryTeal),
                      ),
                    ),
                  ),
                  const Gap(20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hero() => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF00C9B7), Color(0xFF00A8B5)]),
          borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 44,
              backgroundColor: Colors.white,
              child: Icon(Icons.card_giftcard, size: 44, color: AppColors.primaryTeal),
            ),
            const Gap(12),
            Text('Earn ₹500 for every friend!', style: AppTextStyles.h2.copyWith(color: Colors.white)),
            const Gap(6),
            Text(
              'Invite friends to apply for a FinFlow loan and earn rewards when they get approved',
              textAlign: TextAlign.center,
              style: AppTextStyles.body2.copyWith(color: Colors.white),
            ),
          ],
        ),
      );

  Widget _stepCard(int step, IconData icon, String label) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          CircleAvatar(radius: 14, backgroundColor: AppColors.bgBlueTint, child: Text('$step', style: AppTextStyles.caption)),
          const Gap(8),
          Icon(icon, color: AppColors.primaryTeal),
          const Gap(10),
          Expanded(child: Text(label, style: AppTextStyles.body2)),
        ]),
      );

  Widget _codeCard(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your Referral Code', style: AppTextStyles.caption),
              const Gap(4),
              Text('FINFLOW500', style: AppTextStyles.h2),
            ]),
          ),
          IconButton(
            onPressed: () {
              AppEvents.trackEventAndOpen('refer__code_copied');
              Clipboard.setData(const ClipboardData(text: 'FINFLOW500'));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copied!')));
            },
            icon: const Icon(Icons.copy),
          ),
        ]),
      );

  Widget _shareIcon(IconData icon, Color color, String event) => InkWell(
        onTap: () => AppEvents.trackEventAndOpen(event),
        child: Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
          child: Icon(icon, color: color),
        ),
      );

  Widget _referralRow(String name, String status, String amount, String date, Color color) => InkWell(
        onTap: () => AppEvents.trackEventAndOpen('refer__referral_row_tapped', params: {'name': name}),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: AppTextStyles.body1),
                Text(date, style: AppTextStyles.caption),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(100)),
              child: Text(status, style: AppTextStyles.caption.copyWith(color: color)),
            ),
            const Gap(8),
            Text(amount, style: AppTextStyles.caption),
          ]),
        ),
      );
}
