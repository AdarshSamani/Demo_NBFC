import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:pinput/pinput.dart';
import 'package:shimmer/shimmer.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/formatters.dart';

class TealPillButton extends StatelessWidget {
  const TealPillButton({required this.label, required this.onTap, this.loading = false, super.key});
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 52,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryTeal,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
      ),
      onPressed: loading ? null : onTap,
      child: loading ? const CircularProgressIndicator() : Text(label, style: AppTextStyles.button.copyWith(color: Colors.white)),
    ),
  );
}

class OutlinedPillButton extends StatelessWidget {
  const OutlinedPillButton({required this.label, required this.onTap, super.key});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100))),
      onPressed: onTap,
      child: Text(label),
    ),
  );
}

class GreetingPill extends StatelessWidget {
  const GreetingPill({required this.onArrowTap, super.key});
  final VoidCallback onArrowTap;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(100), border: Border.all(color: AppColors.divider)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Text('Hi! 👋', style: AppTextStyles.body2),
      const Gap(8),
      const Icon(Icons.monetization_on, color: AppColors.accentAmber, size: 18),
      const Gap(4),
      Text('400', style: AppTextStyles.body2),
      const Gap(10),
      const Icon(Icons.account_balance_wallet_outlined, color: AppColors.textSecondary, size: 18),
      const Gap(4),
      Text('₹0', style: AppTextStyles.body2),
      InkWell(onTap: onArrowTap, child: const Padding(padding: EdgeInsets.only(left: 8), child: Icon(Icons.chevron_right))),
    ]),
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({required this.title, this.viewAll, super.key});
  final String title;
  final String? viewAll;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(title, style: AppTextStyles.h2),
      if (viewAll != null) Text(viewAll!, style: AppTextStyles.body2.copyWith(color: AppColors.textTeal)),
    ],
  );
}

class StepProgressRow extends StatelessWidget {
  const StepProgressRow({this.activeIndex = 0, super.key});
  final int activeIndex;
  @override
  Widget build(BuildContext context) {
    final labels = ['Personal details', 'Know your limit', 'Provide KYC'];
    return Row(
      children: List.generate(labels.length, (i) {
        return Expanded(
          child: Column(children: [
            Row(children: [
              CircleAvatar(radius: 8, backgroundColor: i <= activeIndex ? AppColors.primaryTeal : Colors.white, child: i <= activeIndex ? const Icon(Icons.check, size: 10, color: Colors.white) : null),
              if (i < labels.length - 1) const Expanded(child: Divider(color: AppColors.divider)),
            ]),
            const Gap(6),
            Text(labels[i], style: AppTextStyles.caption, textAlign: TextAlign.center),
          ]),
        );
      }),
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({required this.title, required this.subtitle, required this.limit, required this.cta, super.key});
  final String title;
  final String subtitle;
  final int limit;
  final String cta;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 12)]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(title, style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w700)),
        Container(height: 40, width: 40, decoration: BoxDecoration(color: AppColors.bgBlueTint, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.account_balance_wallet, color: AppColors.primaryTeal)),
      ]),
      const Gap(4),
      Text(subtitle, style: AppTextStyles.caption),
      const Gap(14),
      Text('Get credit limit of up to', style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary)),
      const Gap(4),
      Text(AppFormatters.inr(limit), style: AppTextStyles.display),
      const Gap(16),
      const StepProgressRow(activeIndex: 0),
      const Spacer(),
      TealPillButton(label: cta, onTap: () {}),
    ]),
  );
}

class TrendingCard extends StatelessWidget {
  const TrendingCard({required this.title, super.key});
  final String title;
  @override
  Widget build(BuildContext context) => Container(
    width: MediaQuery.of(context).size.width * 0.45,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.primaryNavy, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: AppTextStyles.body1.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
      const Spacer(),
      Align(alignment: Alignment.bottomRight, child: Container(height: 70, width: 70, decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.workspace_premium, color: AppColors.accentAmber))),
    ]),
  );
}

class AllProductsGrid extends StatelessWidget {
  const AllProductsGrid({super.key});
  @override
  Widget build(BuildContext context) {
    Widget item(String title, IconData icon, {String? badge, String? sub}) => Column(children: [
      Stack(children: [
        Container(height: 44, width: 44, decoration: BoxDecoration(color: AppColors.bgBlueTint, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppColors.primaryTeal)),
        if (badge != null) Positioned(right: -3, top: -3, child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.accentRed, borderRadius: BorderRadius.circular(100)), child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 9)))),
      ]),
      const Gap(8),
      Text(title, style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary), textAlign: TextAlign.center),
      if (sub != null) Text(sub, style: AppTextStyles.caption, textAlign: TextAlign.center),
    ]);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        item('Instant Cash', Icons.currency_rupee, sub: 'by ESPL'),
        item('Loan Against M...', Icons.bar_chart),
        item('Super Top-up', Icons.shield_outlined, badge: 'New'),
        item('View More', Icons.keyboard_arrow_down),
      ]),
    );
  }
}

class ReferBanner extends StatelessWidget {
  const ReferBanner({this.onReferTap, super.key});
  final VoidCallback? onReferTap;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(color: AppColors.bgCream, borderRadius: BorderRadius.circular(16)),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Refer A Friend', style: AppTextStyles.h2.copyWith(color: AppColors.accentOrange)),
        const Gap(6),
        Text('Welcome to the world of earnings', style: AppTextStyles.body2),
        const Gap(16),
        SizedBox(width: 130, child: TealPillButton(label: 'Refer now', onTap: onReferTap ?? () {})),
      ])),
      Container(height: 110, width: 90, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.phone_iphone, color: AppColors.primaryTeal)),
    ]),
  );
}

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});
  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFFF5F0E8),
    padding: const EdgeInsets.all(20),
    child: Column(children: [
      Row(children: [
        const CircleAvatar(radius: 40, backgroundColor: AppColors.primaryTeal, child: Icon(Icons.person, color: Colors.white, size: 42)),
        const Gap(14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Text('Customer ID : FF10293847', style: AppTextStyles.body2), const Gap(4), const Icon(Icons.copy, size: 16)]),
          const Gap(8),
          Text('Edit profile | Notification | Help', style: AppTextStyles.body2.copyWith(color: AppColors.primaryTeal)),
        ])),
      ]),
    ]),
  );
}

class RewardsBanner extends StatelessWidget {
  const RewardsBanner({super.key});
  @override
  Widget build(BuildContext context) => Container(
    color: const Color(0xFF1A1A2A),
    padding: const EdgeInsets.all(14),
    child: Row(children: [
      const Icon(Icons.monetization_on, color: AppColors.accentAmber),
      const Gap(8),
      Expanded(child: Text('Rewards and many more', style: AppTextStyles.body1.copyWith(color: Colors.white))),
      Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), decoration: BoxDecoration(color: AppColors.primaryTeal, borderRadius: BorderRadius.circular(100)), child: Text('View More', style: AppTextStyles.caption.copyWith(color: Colors.white))),
    ]),
  );
}

class ResourceListTile extends StatelessWidget {
  const ResourceListTile({required this.icon, required this.label, super.key});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: AppColors.textSecondary),
    title: Text(label, style: AppTextStyles.body1),
    trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
    dense: true,
  );
}

class ActionTile extends StatelessWidget {
  const ActionTile({required this.title, required this.icon, required this.color, super.key});
  final String title;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 220,
    margin: const EdgeInsets.only(right: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
    child: Row(children: [Icon(icon, color: AppColors.primaryTeal), const Gap(8), Expanded(child: Text(title, style: AppTextStyles.body1)), const Icon(Icons.chevron_right)]),
  );
}

class StatusChip extends StatelessWidget {
  const StatusChip({required this.label, required this.color, super.key});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(100)),
    child: Text(label, style: AppTextStyles.caption.copyWith(color: color, fontWeight: FontWeight.w700)),
  );
}

class CreditScoreGauge extends StatelessWidget {
  const CreditScoreGauge({required this.score, super.key});
  final int score;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 220,
    child: PieChart(PieChartData(
      startDegreeOffset: 180,
      sectionsSpace: 0,
      centerSpaceRadius: 80,
      sections: [PieChartSectionData(value: 70, color: AppColors.primaryTeal, radius: 20), PieChartSectionData(value: 30, color: AppColors.divider, radius: 20)],
    )),
  );
}

class ShimmerCard extends StatelessWidget {
  const ShimmerCard({super.key});
  @override
  Widget build(BuildContext context) => Shimmer.fromColors(
    baseColor: Colors.grey.shade300,
    highlightColor: Colors.grey.shade100,
    child: Container(height: 120, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16))),
  );
}

class OTPInputRow extends StatelessWidget {
  const OTPInputRow({super.key});
  @override
  Widget build(BuildContext context) => Pinput(length: 6, defaultPinTheme: PinTheme(width: 48, height: 56, textStyle: AppTextStyles.h3, decoration: BoxDecoration(border: Border.all(color: AppColors.divider), borderRadius: BorderRadius.circular(12))));
}
