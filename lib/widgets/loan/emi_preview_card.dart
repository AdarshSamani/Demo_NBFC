import 'dart:math';

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';

class EmiPreviewCard extends StatelessWidget {
  const EmiPreviewCard({
    required this.principal,
    required this.tenureMonths,
    this.ratePerAnnum = 18,
    super.key,
  });

  final double principal;
  final int tenureMonths;
  final double ratePerAnnum;

  @override
  Widget build(BuildContext context) {
    final r = ratePerAnnum / 12 / 100;
    final n = tenureMonths;
    final numerator = principal * r * pow(1 + r, n);
    final denominator = pow(1 + r, n) - 1;
    final emi = numerator / denominator;
    final totalPayable = emi * n;
    final interest = totalPayable - principal;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('EMI Preview', style: AppTextStyles.h3),
          const Gap(10),
          _row('Estimated Monthly EMI', AppFormatters.inr(emi)),
          _row('Total Interest', AppFormatters.inr(interest)),
          _row('Total Payable', AppFormatters.inr(totalPayable)),
        ],
      ),
    );
  }

  Widget _row(String key, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(key)),
          Text(value, style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
