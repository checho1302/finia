import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class MainScaffold extends StatelessWidget {
  final Widget child;
  const MainScaffold({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    if (loc.startsWith('/transactions')) return 1;
    if (loc.startsWith('/budgets')) return 2;
    if (loc.startsWith('/goals')) return 3;
    if (loc.startsWith('/ai')) return 4;
    if (loc.startsWith('/profile')) return 5;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final index = _currentIndex(context);
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
        ),
        child: NavigationBar(
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.primary.withAlpha(40),
          selectedIndex: index,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          onDestinationSelected: (i) {
            switch (i) {
              case 0: context.go('/dashboard');
              case 1: context.go('/transactions');
              case 2: context.go('/budgets');
              case 3: context.go('/goals');
              case 4: context.go('/ai');
              case 5: context.go('/profile');
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Text('🏠', style: TextStyle(fontSize: 24)),
              label: '',
            ),
            NavigationDestination(
              icon: Text('💸', style: TextStyle(fontSize: 24)),
              label: '',
            ),
            NavigationDestination(
              icon: Text('📊', style: TextStyle(fontSize: 24)),
              label: '',
            ),
            NavigationDestination(
              icon: Text('🎯', style: TextStyle(fontSize: 24)),
              label: '',
            ),
            NavigationDestination(
              icon: Text('🤖', style: TextStyle(fontSize: 24)),
              label: '',
            ),
            NavigationDestination(
              icon: Text('👤', style: TextStyle(fontSize: 24)),
              label: '',
            ),
          ],
        ),
      ),
    );
  }
}
