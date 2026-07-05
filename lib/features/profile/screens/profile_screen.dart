import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../screens/edit_profile_screen.dart';
import '../../../screens/refer_screen.dart';
import '../../../services/auth_service.dart';
import '../../../utils/app_events.dart';
import '../../../screens/auth/login_screen.dart';
import '../../../widgets/shared_widgets.dart' show ResourceListTile;

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(context),
          _promoBanner(),
          const Gap(12),
          _upgradeCard(),
          const Gap(14),
          _sectionLabel('Resources'),
          _listGroup([
            _tile(Icons.description_outlined, 'Loan details & documents', 'loan_details_tapped'),
            _tile(Icons.stars_outlined, 'FinFlow Advantage', 'advantage_tapped'),
            InkWell(
              onTap: () {
                AppEvents.trackEvent('profile__refer_tapped');
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ReferScreen()));
              },
              child: const ResourceListTile(icon: Icons.card_giftcard, label: 'Refer a Friend'),
            ),
            _tile(Icons.menu_book_outlined, 'Learn', 'learn_tapped'),
            _tile(Icons.info_outline, 'About us', 'about_us_tapped'),
            _tile(Icons.star_border, 'Rate us', 'rate_us_tapped'),
          ]),
          const Gap(14),
          _sectionLabel('Account actions'),
          _listGroup([
            _tile(Icons.settings_outlined, 'Settings', 'settings_tapped'),
            _logoutTile(context),
          ]),
          const Gap(90),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    // TODO: [SDK INTEGRATION] This userId is passed to meSend.login() in AuthService
    final userId = AuthService.instance.currentUserId ?? 'FINFLOW_1183176664';

    return Container(
      color: const Color(0xFFF5F0E8),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.primaryTeal,
                child: Icon(Icons.person, color: Colors.white, size: 38),
              ),
              const Gap(12),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text('Customer ID: $userId', style: AppTextStyles.body2),
                    ),
                    InkWell(
                      onTap: () => AppEvents.trackEventAndOpen('customer_id_copied'),
                      child: const Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: Icon(Icons.copy, size: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Gap(12),
          Wrap(
            spacing: 12,
            children: [
              _linkText(
                'Edit profile',
                () {
                  AppEvents.trackEvent('edit_profile_tapped');
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()));
                },
              ),
              _linkText('Notification', () => AppEvents.trackEventAndOpen('notification_tapped')),
              _linkText('Help', () => AppEvents.trackEventAndOpen('help_tapped')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _linkText(String label, VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: Text(label, style: AppTextStyles.body2.copyWith(color: AppColors.primaryTeal)),
  );

  Widget _promoBanner() => Container(
    color: const Color(0xFF1A1A2A),
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        const CircleAvatar(
          radius: 14,
          backgroundColor: AppColors.accentOrange,
          child: Text('F', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ),
        const Gap(10),
        Expanded(
          child: Text(
            'FinFlow Rewards and many more',
            style: AppTextStyles.body1.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
        InkWell(
          onTap: () => AppEvents.trackEventAndOpen('rewards_view_more_tapped'),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primaryTeal,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text('View More', style: AppTextStyles.caption.copyWith(color: Colors.white)),
          ),
        ),
      ],
    ),
  );

  Widget _upgradeCard() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => AppEvents.trackEventAndOpen('upgrade_limit_tapped'),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.bgBlueTint, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            const Icon(Icons.account_balance_wallet_outlined, color: AppColors.primaryTeal),
            const Gap(10),
            Expanded(child: Text('Upgrade your limit', style: AppTextStyles.body1)),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    ),
  );

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Text(text, style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary)),
  );

  Widget _listGroup(List<Widget> children) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Column(children: children),
  );

  Widget _tile(IconData icon, String label, String event) => InkWell(
    onTap: () => AppEvents.trackEventAndOpen(event),
    child: ResourceListTile(icon: icon, label: label),
  );

  Widget _logoutTile(BuildContext context) => ListTile(
    onTap: () async {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout from FinFlow?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Logout'),
            ),
          ],
        ),
      );

      if (confirm == true) {
        await AppEvents.trackEvent('profile__logout_confirmed');
        await AuthService.instance.logout();

        if (context.mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute<void>(builder: (_) => const SessionLoginScreen()),
            (route) => false,
          );
        }
      }
    },
    leading: const Icon(Icons.logout, color: AppColors.accentRed),
    title: Text('Logout', style: AppTextStyles.body1.copyWith(color: AppColors.accentRed)),
    trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
    dense: true,
  );
}
