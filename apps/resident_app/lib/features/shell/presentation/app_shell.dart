import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_bottom_nav.dart';
import 'create_sheet.dart';

/// Frame of the four tab screens: each tab keeps its own navigation stack
/// (go_router [StatefulNavigationShell]) and the bottom menu stays visible on
/// the tab roots and on viewing screens. Creation screens, sign-in and
/// verification are routes outside the shell, so the menu is hidden there.
///
/// Android back: inside a stack it goes one step back (the tab navigator
/// handles it first); on the root of a tab other than Home it goes to Home;
/// on Home it leaves the app.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final onHome = navigationShell.currentIndex == 0;
    return PopScope(
      canPop: onHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          navigationShell.goBranch(0);
        }
      },
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: AppBottomNav(
          currentIndex: navigationShell.currentIndex,
          // Tapping the active tab again returns to its root.
          onTab: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          onCreate: () => showCreateSheet(context),
        ),
      ),
    );
  }
}
