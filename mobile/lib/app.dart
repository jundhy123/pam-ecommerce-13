import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'core/motion/wfash_motion.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/glass_surface.dart';
import 'core/widgets/wfash_motion_widgets.dart';
import 'features/auth/data/auth_service.dart';
import 'features/cart/cart_database.dart';
import 'features/cart/cart_page.dart';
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
                : const Duration(milliseconds: 520),
            switchInCurve: Curves.easeInOutSine,
            switchOutCurve: Curves.easeInOutSine,
            transitionBuilder: _stageTransition,
            child: switch (stage) {
              0 => WfashSplash(
                  key: const ValueKey('splash'),
                  onComplete: () async {
                    final hasSession = await AuthService.hasSavedSession();

                    if (mounted) {
                      setState(() => stage = hasSession ? 2 : 1);
                    }
                  },
                ),
              1 => WfashAuthScreen(
                  key: const ValueKey('login'),
                  onEnter: () => setState(() => stage = 2),
                ),
              _ => StudioShell(
                  key: const ValueKey('studio'),
                  onLogout: () => setState(() => stage = 1),
                ),
            },
          ),
        ),
      );

  Widget _stageTransition(Widget child, Animation<double> animation) {
    final content = child.key == const ValueKey('login')
        ? SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, .015),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          )
        : child;

    return FadeTransition(opacity: animation, child: content);
  }
}

class StudioShell extends StatefulWidget {
  const StudioShell({
    super.key,
    required this.onLogout,
  });

  final VoidCallback onLogout;

  @override
  State<StudioShell> createState() => _StudioShellState();
}

class _StudioShellState extends State<StudioShell> {
  final catalog = DemoCatalog();
  final searchFocus = FocusNode();
  int tab = 0;
  int cartCount = 0;
  bool isAdmin = false;
  String userName = 'Pelanggan WFASH';
  String userEmail = '';

  @override
  void initState() {
    super.initState();
    catalog.loadFromApi();
    _loadAccountInfo();
    _refreshCartCount();
  }

  Future<void> _loadAccountInfo() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser != null && mounted) {
      setState(() {
        if ((firebaseUser.displayName ?? '').trim().isNotEmpty) {
          userName = firebaseUser.displayName!.trim();
        }
        userEmail = firebaseUser.email ?? '';
      });
    }

    try {
      final profile = await AuthService().getCurrentProfile();
      final role = profile['role'];
      final roleName = role is Map
          ? role['name']?.toString().toLowerCase() ?? ''
          : role?.toString().toLowerCase() ?? '';
      final remoteName = profile['name']?.toString().trim() ?? '';
      final remoteEmail = profile['email']?.toString().trim() ?? '';
      if (!mounted) return;
      setState(() {
        isAdmin = roleName == 'admin';
        if (remoteName.isNotEmpty) userName = remoteName;
        if (remoteEmail.isNotEmpty) userEmail = remoteEmail;
      });
    } catch (_) {
      if (mounted) setState(() => isAdmin = false);
    }
  }

  Future<void> _refreshCartCount() async {
    try {
      final items = await CartDatabase.instance.getItems(AuthService.cartUserId);
      final totalQty = items.fold<int>(0, (sum, item) => sum + item.qty);
      if (!mounted) return;
      setState(() => cartCount = totalQty);
    } catch (_) {
      // Abaikan jika SQLite belum siap.
    }
  }

  Future<void> openCart() async {
    await Navigator.of(context).push(
      WfashPageRoute(
        context: context,
        builder: (_) => CartPage(userId: AuthService.cartUserId),
      ),
    );
    await _refreshCartCount();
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
            top: false,
            bottom: false,
            child: IndexedStack(
              index: tab,
              children: [
                TabMotion(
                  active: tab == 0,
                  child: MarketplaceScreen(
                    catalog: catalog,
                    cartCount: cartCount,
                    onCart: openCart,
                    onCartChanged: _refreshCartCount,
                    onSearch: openSearch,
                  ),
                ),
                TabMotion(
                  active: tab == 1,
                  child: MarketplaceScreen(
                    catalog: catalog,
                    discover: true,
                    cartCount: cartCount,
                    onCart: openCart,
                    onCartChanged: _refreshCartCount,
                    onSearch: openSearch,
                    searchFocus: searchFocus,
                  ),
                ),
                TabMotion(
                  active: tab == 2,
                  child: ProfileScreen(
                    catalog: catalog,
                    cartCount: cartCount,
                    onCart: openCart,
                    onLogout: widget.onLogout,
                    isAdmin: isAdmin,
                    userName: userName,
                    userEmail: userEmail,
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: FloatingPillNav(
          activeIndex: tab == 2 ? 3 : tab,
          items: [
            const FloatingNavItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: 'Beranda',
            ),
            const FloatingNavItem(
              icon: Icons.search_rounded,
              activeIcon: Icons.manage_search_rounded,
              label: 'Cari',
            ),
            FloatingNavItem(
              icon: Icons.shopping_bag_outlined,
              activeIcon: Icons.shopping_bag_rounded,
              label: 'Keranjang',
              badgeCount: cartCount,
            ),
            FloatingNavItem(
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: isAdmin ? 'Admin' : 'Profil',
              showDot: isAdmin,
            ),
          ],
          onTap: (idx) {
            FocusManager.instance.primaryFocus?.unfocus();
            if (idx == 2) {
              openCart();
              return;
            }
            final targetTab = idx == 3 ? 2 : idx;
            setState(() => tab = targetTab);
            if (targetTab == 2) {
              _loadAccountInfo();
            } else {
              catalog.loadFromApi();
            }
            _refreshCartCount();
          },
        ),
      );
}
