import 'package:flutter/material.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_text_styles.dart';
import 'features/home/screens/home_screen.dart';
import 'features/products/screens/products_screen.dart';
import 'features/profile/screens/profile_screen.dart';
import 'services/me_send_service.dart';
import 'screens/emi_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  final screens = const [HomeScreen(), ProductsScreen(), EmiScreen(), ProfileScreen()];
  final labels = const ['Home', 'Products', 'EMI', 'More'];
  final icons = const [Icons.home_rounded, Icons.grid_view_rounded, Icons.receipt_long, Icons.person_outline];
  bool get _isWidgetTest => WidgetsBinding.instance.runtimeType.toString().contains('TestWidgetsFlutterBinding');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_isWidgetTest) {
        MeSendService.instance.initPage(labels[index].toLowerCase());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: index, children: screens)),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.divider))),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: index,
          onTap: (i) {
            setState(() => index = i);
            if (!_isWidgetTest) {
              MeSendService.instance.initPage(labels[i].toLowerCase());
            }
          },
          selectedItemColor: AppColors.primaryTeal,
          unselectedItemColor: const Color(0xFF9E9E9E),
          selectedLabelStyle: AppTextStyles.navLabel,
          unselectedLabelStyle: AppTextStyles.navLabel,
          items: List.generate(labels.length, (i) {
            return BottomNavigationBarItem(
              icon: Icon(icons[i], size: 22),
              label: labels[i],
            );
          }),
        ),
      ),
    );
  }
}
