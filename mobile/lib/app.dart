
import 'package:flutter/material.dart';

import 'core/motion/wfash_motion.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/glass_surface.dart';
import 'features/cart/cart_page.dart' show CartPage;
import 'features/cart/cart_database.dart' show wfashUserId;
import 'features/catalog/data/repositories/demo_catalog.dart';
import 'features/catalog/presentation/pages/account_pages.dart';
import 'features/catalog/presentation/pages/marketplace_screen.dart';
import 'features/onboarding/presentation/pages/auth_screen.dart';
import 'features/onboarding/presentation/pages/splash_screen.dart';

class WfashApp extends StatefulWidget {
  const WfashApp({super.key});

  @override
  State<WfashApp> createState() => _WfashAppState();
}

class _WfashAppState extends State<WfashApp> {
  int stage = 0;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'WFASH',
        debugShowCheckedModeBanner: false,
        theme: wfashTheme(),
        home: Builder(
          builder: (context) => AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 650),
            switchInCurve: Curves.easeInOutSine,
            switchOutCurve: Curves.easeInOutSine,
            transitionBuilder: _stageTransition,
            child: switch (stage) {
              0 => WfashSplash(
                  key: const ValueKey('splash'),
                  onComplete: () => setState(() => stage = 1),
                ),
              1 => WfashAuthScreen(
                  key: const ValueKey('login'),
                  onEnter: () => setState(() => stage = 2),
                ),
              _ => const StudioShell(key: ValueKey('studio')),
            },
          ),
        ),
      );

  Widget _stageTransition(Widget child, Animation<double> animation) {
    // Keep the emblem still while the login settles gently into place.
    final content = child.key == const ValueKey('login')
        ? SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, .012),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          )
        : child;

    return FadeTransition(opacity: animation, child: content);
  }
}

class StudioShell extends StatefulWidget {
  const StudioShell({super.key});

  @override
  State<StudioShell> createState() => _StudioShellState();
}

class _StudioShellState extends State<StudioShell> {
  final catalog = DemoCatalog();
  final searchFocus = FocusNode();
  int tab = 0;

  void openCart() {
    Navigator.of(context).push(
      WfashPageRoute(
        context: context,
        builder: (_) => const CartPage(userId: wfashUserId),
      ),
    );
  }

  void openSearch() {
    setState(() => tab = 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) searchFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    searchFocus.dispose();
    catalog.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        extendBody: true,
        body: WfashBackdrop(
          child: SafeArea(
            bottom: false,
            child: IndexedStack(
              index: tab,
              children: [
                TabMotion(
                  active: tab == 0,
                  child: MarketplaceScreen(
                    catalog: catalog,
                    onCart: openCart,
                    onSearch: openSearch,
                  ),
                ),
                TabMotion(
                  active: tab == 1,
                  child: MarketplaceScreen(
                    catalog: catalog,
                    discover: true,
                    onCart: openCart,
                    onSearch: openSearch,
                    searchFocus: searchFocus,
                  ),
                ),
                TabMotion(
                  active: tab == 2,
                  child: ProfileScreen(
                    catalog: catalog,
                    onCart: openCart,
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: GlassSurface(
            radius: 28,
            child: NavigationBar(
              height: 68,
              elevation: 0,
              backgroundColor: Colors.transparent,
              indicatorColor: const Color(0xffded2f1),
              labelBehavior:
                  NavigationDestinationLabelBehavior.alwaysShow,
              selectedIndex: tab,
              onDestinationSelected: (value) {
                FocusManager.instance.primaryFocus?.unfocus();
                setState(() => tab = value);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Beranda',
                ),
                NavigationDestination(
                  icon: Icon(Icons.search_rounded),
                  selectedIcon: Icon(Icons.manage_search_rounded),
                  label: 'Cari',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profil',
                ),
              ],
            ),
          ),
        ),
      );
}
