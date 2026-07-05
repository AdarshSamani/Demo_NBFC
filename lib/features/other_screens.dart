import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:lottie/lottie.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../config/routes.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../widgets/shared_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.primaryTeal,
    body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.savings, size: 74, color: Colors.white),
      const Gap(8),
      Text('FinFlow', style: AppTextStyles.h1.copyWith(color: Colors.white)),
      Text('Fast. Friendly. Financially Smart.', style: AppTextStyles.body2.copyWith(color: Colors.white)),
    ])),
  );
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        Expanded(
          child: PageView(
            controller: controller,
            children: const [_OnboardingSlide('Instant Loans', Icons.flash_on), _OnboardingSlide('Track EMIs', Icons.track_changes), _OnboardingSlide('Grow Credit', Icons.trending_up)],
          ),
        ),
        SmoothPageIndicator(controller: controller, count: 3, effect: const WormEffect(dotColor: AppColors.divider, activeDotColor: AppColors.primaryTeal)),
        const Gap(16),
        TealPillButton(label: 'Get Started', onTap: () => Navigator.pushNamed(context, AppRoutes.phoneLogin)),
        const Gap(18),
      ]),
    ),
  );
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide(this.title, this.icon);
  final String title;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 110, color: AppColors.primaryTeal), const Gap(16), Text(title, style: AppTextStyles.h1)]);
}

class PhoneLoginScreen extends StatelessWidget {
  const PhoneLoginScreen({super.key});
  @override
  Widget build(BuildContext context) => _SimpleAuth(title: 'Welcome to FinFlow', child: Column(children: [
    TextField(decoration: InputDecoration(prefixIcon: const Padding(padding: EdgeInsets.all(12), child: Text('+91')), hintText: 'Enter mobile number', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))),
    const Gap(18),
    TealPillButton(label: 'Continue', onTap: () => Navigator.pushNamed(context, AppRoutes.otp)),
  ]));
}

class OTPScreen extends StatelessWidget {
  const OTPScreen({super.key});
  @override
  Widget build(BuildContext context) => _SimpleAuth(title: 'Verify OTP', child: Column(children: [
    const OTPInputRow(),
    const Gap(12),
    Text('Resend in 00:29', style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary)),
    const Gap(18),
    TealPillButton(label: 'Verify', onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.shell)),
  ]));
}

class _SimpleAuth extends StatelessWidget {
  const _SimpleAuth({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(title, style: AppTextStyles.h1), const Gap(24), child]),
    ),
  );
}

class HubScreen extends StatelessWidget {
  const HubScreen({super.key});
  @override
  Widget build(BuildContext context) => _BasicScreen(title: 'Hub', children: const [ShimmerCard(), Gap(10), ShimmerCard()]);
}

class MyFibeScreen extends StatelessWidget {
  const MyFibeScreen({super.key});
  @override
  Widget build(BuildContext context) => _BasicScreen(title: 'My FinFlow', children: [
    _tile('Active Loan', '₹2,50,000'),
    const Gap(10),
    _tile('Next EMI Due', '25 Apr 2026'),
  ]);
}

class FiboScreen extends StatelessWidget {
  const FiboScreen({super.key});
  @override
  Widget build(BuildContext context) => _BasicScreen(title: 'Fibo Assistant', children: [_tile('Ask Fibo anything', 'Try: How do I improve my score?')]);
}

class LoanAmountScreen extends StatelessWidget {
  const LoanAmountScreen({super.key});
  @override
  Widget build(BuildContext context) => _BasicScreen(title: 'Choose Loan Amount', children: [_tile('Amount', '₹3,00,000'), const Gap(10), _chips(['6 mo', '12 mo', '18 mo'])]);
}

class LoanEligibilityScreen extends StatelessWidget {
  const LoanEligibilityScreen({super.key});
  @override
  Widget build(BuildContext context) => _BasicScreen(title: 'Loan Eligibility', children: [_tile('Employment Type', 'Salaried'), const Gap(10), _tile('Income', '₹75,000 / month')]);
}

class DocumentUploadScreen extends StatelessWidget {
  const DocumentUploadScreen({super.key});
  @override
  Widget build(BuildContext context) => _BasicScreen(title: 'Upload Documents', children: [Container(height: 110, decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.primaryTeal, style: BorderStyle.solid)), child: const Center(child: Text('Upload PAN / Aadhaar')))]);
}

class LoanApprovedScreen extends StatelessWidget {
  const LoanApprovedScreen({super.key});
  @override
  Widget build(BuildContext context) => _BasicScreen(title: 'Loan Approved', children: [
    SizedBox(height: 150, child: Lottie.network('https://assets2.lottiefiles.com/packages/lf20_jbrw3hcz.json', repeat: true)),
    _tile('Approved Amount', '₹4,50,000'),
    const Gap(14),
    const TealPillButton(label: 'Accept Offer', onTap: null),
  ]);
}

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});
  @override
  Widget build(BuildContext context) => _BasicScreen(title: 'Payment', children: [_tile('Due Amount', '₹8,240'), const Gap(10), _chips(['UPI', 'Netbanking', 'Card'])]);
}

class TransactionHistoryScreen extends StatelessWidget {
  const TransactionHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) => _BasicScreen(title: 'Transaction History', children: [_tile('Apr 2026', '3 Transactions'), const Gap(8), const StatusChip(label: 'Paid', color: AppColors.successGreen)]);
}

class CreditScoreScreen extends StatelessWidget {
  const CreditScoreScreen({super.key});
  @override
  Widget build(BuildContext context) => _BasicScreen(title: 'Credit Score', children: const [CreditScoreGauge(score: 762)]);
}

class ProfileEditScreen extends StatelessWidget {
  const ProfileEditScreen({super.key});
  @override
  Widget build(BuildContext context) => _BasicScreen(title: 'Edit Profile', children: [TextField(decoration: _d('Full Name')), const Gap(10), TextField(decoration: _d('Email'))]);
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) => _BasicScreen(title: 'Notifications', children: [_tile('Today', 'EMI due in 2 days'), const Gap(8), _tile('Yesterday', 'Offer unlocked for you')]);
}

class ReferScreen extends StatelessWidget {
  const ReferScreen({super.key});
  @override
  Widget build(BuildContext context) => _BasicScreen(title: 'Refer & Earn', children: const [ReferBanner()]);
}

class LendingPartnersScreen extends StatelessWidget {
  const LendingPartnersScreen({super.key});
  @override
  Widget build(BuildContext context) => _BasicScreen(title: 'Lending Partners', children: [_chips(['HDFC', 'ICICI', 'Axis', 'IDFC'])]);
}

class _BasicScreen extends StatelessWidget {
  const _BasicScreen({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title, style: AppTextStyles.h3)),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    ),
  );
}

Widget _tile(String title, String value) => Container(
  width: double.infinity,
  padding: const EdgeInsets.all(14),
  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: AppTextStyles.caption), const Gap(4), Text(value, style: AppTextStyles.h3)]),
);

Widget _chips(List<String> values) => Wrap(
  spacing: 8,
  children: values.map((e) => Chip(label: Text(e), backgroundColor: Colors.white)).toList(),
);

InputDecoration _d(String hint) => InputDecoration(
  hintText: hint,
  fillColor: Colors.white,
  filled: true,
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
);
