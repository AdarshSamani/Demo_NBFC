import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/formatters.dart';
import '../utils/app_events.dart';

class EmiScreen extends StatelessWidget {
  const EmiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const overdueAmount = 1200;
    const emiAmount = 4250;
    const totalLoanAmount = 120000;
    const amountPaid = 28500;
    final today = DateTime.now();
    final nextDue = DateTime(today.year, today.month + 1, 10);
    final rowThreeStatus = today.day > 10 ? 'OVERDUE' : 'UPCOMING';
    final rowThreeDate = DateTime(today.year, today.month, (today.day - 5).clamp(1, 28));
    final schedule = [
      {'month': 'two_months_ago', 'date': DateTime(today.year, today.month - 2, 10), 'status': 'PAID'},
      {'month': 'one_month_ago', 'date': DateTime(today.year, today.month - 1, 10), 'status': 'PAID'},
      {'month': 'current_month', 'date': rowThreeDate, 'status': rowThreeStatus},
      {'month': 'next_month', 'date': DateTime(today.year, today.month + 1, 10), 'status': 'UPCOMING'},
      {'month': 'two_months_next', 'date': DateTime(today.year, today.month + 2, 10), 'status': 'UPCOMING'},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryTeal,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Upcoming EMI', style: AppTextStyles.h3.copyWith(color: Colors.white)),
                const Gap(10),
                Text('Next Due Date', style: AppTextStyles.caption.copyWith(color: Colors.white70)),
                Text(AppFormatters.dayMonthYear(nextDue), style: AppTextStyles.body1.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                const Gap(8),
                Text('EMI Amount', style: AppTextStyles.caption.copyWith(color: Colors.white70)),
                Text('₹4,250', style: AppTextStyles.h2.copyWith(color: Colors.white)),
                const Gap(14),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primaryTeal,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                    ),
                    onPressed: () => AppEvents.trackEventAndOpen('pay_now_tapped'),
                    child: Text(
                      'Pay Now',
                      style: AppTextStyles.button.copyWith(color: AppColors.primaryTeal),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Gap(12),
          if (overdueAmount > 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.accentRed.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.accentRed.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppColors.accentRed),
                  const Gap(10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Overdue Payment', style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w700)),
                        Text('₹1,200', style: AppTextStyles.h3.copyWith(color: AppColors.accentRed)),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => AppEvents.trackEventAndOpen('clear_dues_tapped'),
                    child: const Text('Clear Dues'),
                  ),
                ],
              ),
            ),
          const Gap(12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Loan Summary', style: AppTextStyles.h3),
                const Gap(10),
                Row(
                  children: [
                    Expanded(child: _summaryText('Total Loan Amount', '₹1,20,000')),
                    Expanded(child: _summaryText('Amount Paid', '₹28,500')),
                    Expanded(child: _summaryText('Remaining', '₹91,500')),
                  ],
                ),
                const Gap(10),
                LinearProgressIndicator(
                  value: amountPaid / totalLoanAmount,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(99),
                  backgroundColor: AppColors.divider,
                  valueColor: const AlwaysStoppedAnimation(AppColors.primaryTeal),
                ),
              ],
            ),
          ),
          const Gap(16),
          Text('EMI Schedule', style: AppTextStyles.h2),
          const Gap(8),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: schedule.length,
            separatorBuilder: (_, index) => const Gap(8),
            itemBuilder: (_, i) {
              final row = schedule[i];
              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => AppEvents.trackEventAndOpen('emi_row_tapped', params: {'month': row['month']}),
                child: Ink(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                  child: ListTile(
                    title: Text(AppFormatters.dayMonthYear(row['date']! as DateTime), style: AppTextStyles.body1),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('₹$emiAmount', style: AppTextStyles.caption),
                        // TODO: Replace with actual loan type from user's active loan
                        Text('Personal Loan EMI', style: AppTextStyles.caption),
                      ],
                    ),
                    trailing: _statusChip(row['status']! as String),
                  ),
                ),
              );
            },
          ),
          const Gap(90),
        ],
      ),
    );
  }

  Widget _summaryText(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        const Gap(4),
        Text(value, style: AppTextStyles.body2.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _statusChip(String status) {
    switch (status) {
      case 'PAID':
        return _chip('PAID', AppColors.successGreen, Icons.check_circle_outline);
      case 'OVERDUE':
        return _chip('OVERDUE', AppColors.accentRed, Icons.warning_amber_rounded);
      default:
        return _chip('UPCOMING', const Color(0xFF607D8B), Icons.schedule);
    }
  }

  Widget _chip(String text, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(100)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const Gap(4),
          Text(text, style: AppTextStyles.caption.copyWith(color: color, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
