import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../core/constants/dummy_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../screens/apply_for_loan_screen.dart';
import '../../../screens/emi_screen.dart';
import '../../../screens/refer_screen.dart';
import '../../../utils/app_events.dart';
import '../../../widgets/shared_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  static const _products = [
    {'name': 'Personal Loan', 'icon': Icons.person_outline, 'color': Color(0xFF039BE5)},
    {'name': 'Car Loan', 'icon': Icons.directions_car_outlined, 'color': Color(0xFF43A047)},
    {'name': 'Bike Loan', 'icon': Icons.two_wheeler_outlined, 'color': Color(0xFFFB8C00)},
    {'name': 'House Repair Loan', 'icon': Icons.home_repair_service_outlined, 'color': Color(0xFF8E24AA)},
    {'name': 'Business Loan', 'icon': Icons.business_center, 'color': Color(0xFF283593)},
    {'name': 'Loan Against Mutual Funds', 'icon': Icons.show_chart, 'color': Color(0xFF6A1B9A)},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Gap(16),
        Center(child: GreetingPill(onArrowTap: () {})),
        const Gap(16),
        _quickActions(),
        const Gap(12),
        _onlineEngagementPlaceholder(),
        const Gap(12),
        _emiEntryPoint(context),
        const Gap(12),
        _heroBanner(),
        const Gap(14),
        SizedBox(
          height: 370,
          child: PageView.builder(
            controller: PageController(viewportFraction: 0.88),
            itemCount: DummyData.products.length,
            itemBuilder: (_, i) {
              final p = DummyData.products[i];
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: ProductCard(title: p['title']! as String, subtitle: p['subtitle']! as String, limit: p['limit']! as int, cta: p['cta']! as String),
              );
            },
          ),
        ),
        const Gap(14),
        _lamfRow(),
        const Gap(20),
        const SectionHeader(title: 'Hand-picked for you!'),
        const Gap(12),
        _handPicked(),
        const Gap(12),
        _outlinedRow(Icons.card_giftcard, 'FinFlow HUB'),
        const Gap(12),
        _promoBanner(),
        const Gap(20),
        const SectionHeader(title: 'Trending'),
        const Gap(12),
        SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: DummyData.trending.length,
            separatorBuilder: (_, index) => const Gap(10),
            itemBuilder: (_, i) => TrendingCard(title: DummyData.trending[i]),
          ),
        ),
        const Gap(20),
        const SectionHeader(title: 'All products'),
        const Gap(10),
        _productsGrid(context),
        const Gap(12),
        _outlinedRow(Icons.handshake_outlined, "FinFlow's Lending Partners"),
        const Gap(20),
        ReferBanner(
          onReferTap: () {
            AppEvents.trackEvent('profile__refer_tapped');
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ReferScreen()));
          },
        ),
        const Gap(90),
      ]),
    );
  }

  Widget _heroBanner() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('FinFlow Milestone', style: AppTextStyles.h3),
        const Gap(6),
        Text('Trusted by 10L+ customers', style: AppTextStyles.body1.copyWith(color: AppColors.textSecondary)),
      ])),
      Container(height: 70, width: 70, decoration: BoxDecoration(color: AppColors.bgBlueTint, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.celebration, color: AppColors.primaryTeal)),
    ]),
  );

  Widget _lamfRow() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.divider)),
    child: Row(children: [
      const Icon(Icons.warning_amber_rounded, color: AppColors.accentAmber),
      const Gap(10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Loan Against Mutual Funds', style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w700)),
        Text('Instant funds just a step away', style: AppTextStyles.caption),
      ])),
      const Icon(Icons.chevron_right),
    ]),
  );

  Widget _handPicked() => SizedBox(
    height: 200,
    child: Row(children: [
      Expanded(
        flex: 2,
        child: Container(
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF00C9B7), Color(0xFF00A8B5)]), borderRadius: BorderRadius.circular(16)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Stack(children: [
              const CircleAvatar(radius: 35, backgroundColor: Colors.white24, child: Icon(Icons.person, color: Colors.white, size: 34)),
              Positioned.fill(child: Align(child: Container(height: 28, width: 28, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.play_arrow, color: AppColors.primaryTeal)))),
            ]),
            const Gap(12),
            Text('FinFlow Intro', style: AppTextStyles.body1.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
            const Gap(8),
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(100)), child: Text('Watch now', style: AppTextStyles.caption.copyWith(color: AppColors.primaryTeal))),
          ]),
        ),
      ),
      const Gap(10),
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Credit score', style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w700)),
            const Spacer(),
            const Icon(Icons.speed, size: 54, color: AppColors.primaryTeal),
            const Spacer(),
            Text('Check now', style: AppTextStyles.body2.copyWith(color: AppColors.primaryTeal, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    ]),
  );

  Widget _outlinedRow(IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.divider)),
    child: Row(children: [Icon(icon, color: AppColors.primaryTeal), const Gap(10), Expanded(child: Text(text, style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w700))), const Icon(Icons.chevron_right)]),
  );

  Widget _promoBanner() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.primaryNavy, borderRadius: BorderRadius.circular(16)),
    child: Row(children: [
      Container(height: 64, width: 64, decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.cake, color: AppColors.accentAmber)),
      const Gap(10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('FinFlow Milestone', style: AppTextStyles.h3.copyWith(color: AppColors.accentOrange)),
        Text('Celebrating a decade of enabling dreams', style: AppTextStyles.body2.copyWith(color: Colors.white)),
      ])),
      const Icon(Icons.chevron_right, color: Colors.white),
    ]),
  );

  Widget _emiEntryPoint(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: () {
      AppEvents.trackEvent('emi_screen_opened');
      Navigator.push(context, MaterialPageRoute(builder: (_) => const Scaffold(body: SafeArea(child: EmiScreen()))));
    },
    child: Ink(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          const Icon(Icons.receipt_long, color: AppColors.primaryTeal),
          const Gap(10),
          Expanded(
            child: Text(
              'My EMI & Repayments →',
              style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    ),
  );

  Widget _quickActions() => Row(
    children: [
      _quickActionItem(Icons.check_circle_outline, 'Check Eligibility', () {
        AppEvents.trackEventAndOpen('check_eligibility_tapped');
      }),
      _quickActionItem(Icons.receipt_long_outlined, 'View Statement', () {
        AppEvents.trackEventAndOpen('view_statement_tapped');
      }),
      _quickActionItem(Icons.support_agent, 'Support', () {
        AppEvents.trackEventAndOpen('support_tapped');
      }),
    ],
  );

  Widget _quickActionItem(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primaryTeal),
              const Gap(6),
              Text(label, style: AppTextStyles.caption, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  Widget _onlineEngagementPlaceholder() => SizedBox(
    height: 160,
    width: double.infinity,
    child: CustomPaint(
      painter: _DashedRectPainter(),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF9FCFB),
          borderRadius: BorderRadius.circular(16),
        ),
        // TODO: Replace with WebView or in-app browser widget
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '[ Online Engagement / Web Content — Insert Here ]',
              style: AppTextStyles.body1.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const Gap(10),
            TextButton(
              onPressed: () => AppEvents.trackEventAndOpen('engagement_banner__open_tapped'),
              child: const Text('Open'),
            ),
          ],
        ),
      ),
    ),
  );
  

  Widget _productsGrid(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.25,
      ),
      itemBuilder: (_, i) {
        final product = _products[i]['name']! as String;
        final icon = _products[i]['icon']! as IconData;
        final color = _products[i]['color']! as Color;
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            AppEvents.trackEvent('product_tapped', params: {'product': product});
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ApplyForLoanScreen(productName: product)),
            );
          },
          child: Ink(
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 52,
                    width: 52,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 34,
                      color: color,
                    ),
                  ),
                  const Spacer(),
                  Text(product, style: AppTextStyles.body2.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _DashedRectPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryTeal.withValues(alpha: 0.5)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    const dashWidth = 8.0;
    const dashSpace = 6.0;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(16),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
