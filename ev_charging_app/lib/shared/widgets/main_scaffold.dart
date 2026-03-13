import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class MainScaffold extends StatelessWidget {
  final Widget child;
  const MainScaffold({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/map')) return 0;
    if (location.startsWith('/charging')) return 0;
    if (location.startsWith('/payment')) return 1;
    if (location.startsWith('/profile')) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final idx = _currentIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        backgroundColor: Colors.white,
        indicatorColor: AppTheme.primaryGreen.withOpacity(0.15),
        onDestinationSelected: (i) {
          switch (i) {
            case 0:
              context.go('/map');
              break;
            case 1:
              context.go('/payment');
              break;
            case 2:
              context.go('/profile');
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map, color: AppTheme.primaryGreen),
            label: '充電地圖',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_outlined),
            selectedIcon:
                Icon(Icons.receipt, color: AppTheme.primaryGreen),
            label: '付款',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon:
                Icon(Icons.person, color: AppTheme.primaryGreen),
            label: '個人',
          ),
        ],
      ),
    );
  }
}
