import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class KycStatusChip extends StatelessWidget {
  const KycStatusChip({required this.status, super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    Color color = AppColors.textSecondary;
    if (status == 'Verified') color = AppColors.successGreen;
    if (status == 'Failed') color = AppColors.accentRed;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        status,
        style: AppTextStyles.caption.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
