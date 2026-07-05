import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../screens/apply_for_loan_screen.dart';
import '../../../utils/app_events.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  static const _products = [
    {
      'name': 'Personal Loan',
      'subtitle': 'Instant personal funding',
      'icon': Icons.person_outline,
      'color': Color(0xFF039BE5),
    },
    {
      'name': 'Car Loan',
      'subtitle': 'Drive your dream car',
      'icon': Icons.directions_car_outlined,
      'color': Color(0xFF43A047),
    },
    {
      'name': 'Bike Loan',
      'subtitle': 'Two-wheeler finance made easy',
      'icon': Icons.two_wheeler_outlined,
      'color': Color(0xFFFB8C00),
    },
    {
      'name': 'House Repair Loan',
      'subtitle': 'Renovate with confidence',
      'icon': Icons.home_repair_service_outlined,
      'color': Color(0xFF8E24AA),
    },
    {
      'name': 'Business Loan',
      'subtitle': 'Fund your business growth',
      'icon': Icons.business_center,
      'color': Color(0xFF283593),
    },
    {
      'name': 'Loan Against Mutual Funds',
      'subtitle': 'Unlock value from your investments',
      'icon': Icons.show_chart,
      'color': Color(0xFF6A1B9A),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('All Products', style: AppTextStyles.h2),
          const Gap(12),
          GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: _products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (_, i) {
              final product = _products[i]['name']! as String;
              final subtitle = _products[i]['subtitle']! as String;
              final icon = _products[i]['icon']! as IconData;
              final color = _products[i]['color']! as Color;
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  AppEvents.trackEvent('product_tapped', params: {'product': product});
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ApplyForLoanScreen(productName: product)),
                  );
                },
                child: Ink(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Align(
                          alignment: Alignment.center,
                          child: Container(
                          height: 64,
                          width: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color.withValues(alpha: 0.15),
                          ),
                          child: Icon(
                            icon,
                            size: 48,
                            color: color,
                          ),
                        ),
                        ),
                        const Spacer(),
                        Text(product, textAlign: TextAlign.center, style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w700)),
                        const Gap(4),
                        Text(subtitle, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
