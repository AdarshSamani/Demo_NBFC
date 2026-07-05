import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../widgets/shared_widgets.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const ProfileHeader(),
        const RewardsBanner(),
        const Gap(12),
        SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: const [
              ActionTile(title: 'Upgrade your limit', icon: Icons.account_balance_wallet_outlined, color: AppColors.bgBlueTint),
              ActionTile(title: 'Boost your savings', icon: Icons.savings_outlined, color: Color(0xFFFFF3CD)),
            ],
          ),
        ),
        const Gap(16),
        _mutedLabel('Resources'),
        const Gap(6),
        _listGroup(const [
          ResourceListTile(icon: Icons.description_outlined, label: 'Loan details & documents'),
          ResourceListTile(icon: Icons.format_list_bulleted_outlined, label: 'FinFlow Advantage'),
          ResourceListTile(icon: Icons.menu_book_outlined, label: 'Learn'),
          ResourceListTile(icon: Icons.info_outline, label: 'About us'),
          ResourceListTile(icon: Icons.star_border, label: 'Rate us'),
        ]),
        const Gap(14),
        _mutedLabel('Account actions'),
        const Gap(6),
        _listGroup(const [
          ResourceListTile(icon: Icons.settings_outlined, label: 'Settings'),
          ResourceListTile(icon: Icons.logout, label: 'Logout'),
        ]),
        const Gap(90),
      ]),
    );
  }

  Widget _mutedLabel(String text) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Text(text, style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary)),
  );

  Widget _listGroup(List<Widget> children) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Column(children: children),
  );
}
