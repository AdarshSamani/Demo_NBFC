import 'package:flutter/material.dart';

import 'config/routes.dart';
import 'core/theme/app_theme.dart';
import 'features/other_screens.dart';
import 'main_shell.dart';
import 'screens/auth/login_screen.dart';
import 'services/me_send_service.dart';

class FinFlowApp extends StatefulWidget {
  const FinFlowApp({super.key, required this.isLoggedIn});

  final bool isLoggedIn;

  @override
  State<FinFlowApp> createState() => _FinFlowAppState();
}

class _FinFlowAppState extends State<FinFlowApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      navigatorKey: _navKey,
      routes: {
        AppRoutes.onboarding: (_) => const OnboardingScreen(),
        AppRoutes.login: (_) => const SessionLoginScreen(),
        AppRoutes.phoneLogin: (_) => const PhoneLoginScreen(),
        AppRoutes.otp: (_) => const OTPScreen(),
        AppRoutes.shell: (_) => const MainShell(),
      },
      builder: (context, child) {
        // PushApp SDK needs a real BuildContext to render popup / banner / PiP.
        // We attach it once after the first frame using the navigator's context.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final navContext = _navKey.currentContext;
          if (navContext != null) {
            MeSendService.instance.setInAppNotification(navContext);
          }
        });
        return child ?? const SizedBox.shrink();
      },
      home: widget.isLoggedIn ? const MainShell() : const SessionLoginScreen(),
    );
  }
}
