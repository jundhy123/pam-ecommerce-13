import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/data/auth_service.dart';
import '../../../cart/cart_page.dart';
import '../../../dashboard/admin_dashboard_page.dart';
import '../../../order_history/customer_order_history_page.dart';
import '../../../order_management/admin_orders_page.dart';
import '../../../payment_verification/admin_payments_page.dart';
import '../../../product/admin_catalog_page.dart';
import '../../../profile_address/presentation/pages/profile_address_page.dart';
import '../../data/repositories/demo_catalog.dart';
import 'catalog_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.catalog,
    required this.onCart,
    required this.onLogout,
    required this.isAdmin,
    this.userName = 'Akun WFASH',
    this.userEmail = '',
    this.cartCount = 0,
  });

  final DemoCatalog catalog;
  final VoidCallback onCart;
  final VoidCallback onLogout;
  final bool isAdmin;
  final String userName;
  final String userEmail;
  final int cartCount;

  String get _initials {
    final trimmed = userName.trim();
    if (trimmed.isEmpty) return isAdmin ? 'AD' : 'W';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  Future<void> _showAccountOptions(BuildContext context) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(8, 0, 8, 12),
                child: Text(
                  'Pengaturan akun',
                  style: TextStyle(
                    color: ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: const Icon(Icons.switch_account_outlined, color: charcoal),
                title: const Text(
                  'Beralih akun',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Keluar dan masuk dengan akun lain'),
                onTap: () => Navigator.pop(sheetContext, 'switch'),
              ),
              const SizedBox(height: 4),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: const Icon(Icons.logout_rounded, color: Color(0xffc53030)),
                title: const Text(
                  'Keluar dari WFASH',
                  style: TextStyle(
                    color: Color(0xffc53030),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () => Navigator.pop(sheetContext, 'logout'),
              ),
            ],
          ),
        ),
      ),
    );

    if (choice == null) return;

    try {
      await AuthService().signOut();
    } catch (_) {
      // Tetap kembali ke layar masuk jika proses keluar mengalami error.
    }

    if (!context.mounted) return;
    onLogout();
  }

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Row(
          children: [
            const Text('Profil'),
            if (isAdmin) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: charcoal,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: gold, width: 1),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified_user_rounded, size: 12, color: gold),
                    SizedBox(width: 4),
                    Text(
                      'ADMIN',
                      style: TextStyle(
                        color: gold,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Keranjang',
            onPressed: onCart,
            icon: Badge(
              isLabelVisible: cartCount > 0,
              backgroundColor: gold,
              textColor: ink,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          _buildIdentityCard(),
          const SizedBox(height: 22),

          // ======== SECTION KHUSUS ADMIN ========
          if (isAdmin) ...[
            const _SectionHeader(
              title: 'PANEL ADMIN',
              subtitle: 'Kelola toko, verifikasi pembayaran, dan pesanan masuk',
              accentColor: gold,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _AdminQuickCard(
                    icon: Icons.local_shipping_outlined,
                    title: 'Pesanan\nMasuk',
                    subtitle: 'Proses & Resi',
                    highlight: true,
                    onTap: () => _open(context, const AdminOrdersPage()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _AdminQuickCard(
                    icon: Icons.fact_check_outlined,
                    title: 'Verifikasi\nBayar',
                    subtitle: 'Bukti Transfer',
                    onTap: () => _open(context, const AdminPaymentsPage()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _MenuGroup(
              children: [
                _ProfileLink(
                  icon: Icons.local_shipping_outlined,
                  label: 'Kelola Semua Pesanan',
                  subtitle: 'Lihat pesanan pelanggan, input resi, & ubah status',
                  badgeText: 'Admin',
                  isAdminItem: true,
                  onTap: () => _open(context, const AdminOrdersPage()),
                ),
                _ProfileLink(
                  icon: Icons.fact_check_outlined,
                  label: 'Verifikasi Pembayaran',
                  subtitle: 'Setujui atau tolak bukti transfer masuk',
                  isAdminItem: true,
                  onTap: () => _open(context, const AdminPaymentsPage()),
                ),
                _ProfileLink(
                  icon: Icons.query_stats_rounded,
                  label: 'Dashboard Penjualan',
                  subtitle: 'Total pendapatan, status pesanan, produk terlaris',
                  isAdminItem: true,
                  onTap: () => _open(context, const AdminDashboardPage()),
                ),
                _ProfileLink(
                  icon: Icons.inventory_2_outlined,
                  label: 'Kelola Kategori & Produk',
                  subtitle: 'Tambah, ubah, dan hapus katalog WFASH',
                  isAdminItem: true,
                  showDivider: false,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminCatalogPage(),
                      ),
                    );
                    await catalog.loadFromApi();
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],

          // ======== SECTION PELANGGAN ========
          _SectionHeader(
            title: isAdmin ? 'AKUN & BELANJA PELANGGAN' : 'AKUN & BELANJA',
            subtitle: isAdmin
                ? 'Akses belanja pribadi dan riwayat pesanan akun ini'
                : 'Kelola profil, alamat pengiriman, dan pesananmu',
          ),
          const SizedBox(height: 10),
          _MenuGroup(
            children: [
              _ProfileLink(
                icon: Icons.person_pin_circle_outlined,
                label: 'Profil & Alamat Pengiriman',
                subtitle: 'Ubah data diri dan titik alamat di peta',
                onTap: () => _open(context, const ProfileAddressPage()),
              ),
              _ProfileLink(
                icon: Icons.receipt_long_outlined,
                label: 'Riwayat & Lacak Pesanan',
                subtitle: 'Bayar, lacak resi, ulas produk, & unduh invoice',
                onTap: () => _open(context, const CustomerOrderHistoryPage()),
              ),
              _ProfileLink(
                icon: Icons.favorite_border_rounded,
                label: 'Produk Favorit',
                subtitle: 'Koleksi yang kamu simpan',
                onTap: () => _open(
                  context,
                  Scaffold(
                    appBar: AppBar(
                      title: const Text('Produk Favorit'),
                      actions: [
                        IconButton(
                          tooltip: 'Keranjang',
                          onPressed: () => _open(
                            context,
                            CartPage(userId: AuthService.cartUserId),
                          ),
                          icon: const Icon(Icons.shopping_bag_outlined),
                        ),
                      ],
                    ),
                    body: SafeArea(
                      child: CatalogScreen(
                        catalog: catalog,
                        favoritesOnly: true,
                      ),
                    ),
                  ),
                ),
              ),
              _ProfileLink(
                icon: Icons.shopping_bag_outlined,
                label: 'Keranjang Belanja',
                subtitle: cartCount > 0
                    ? '$cartCount item siap untuk checkout'
                    : 'Lihat keranjang tersimpan offline (SQLite)',
                badgeText: cartCount > 0 ? '$cartCount' : null,
                showDivider: false,
                onTap: onCart,
              ),
            ],
          ),
          const SizedBox(height: 22),

          // ======== SECTION AKUN ========
          _MenuGroup(
            children: [
              _ProfileLink(
                icon: Icons.manage_accounts_outlined,
                label: 'Keluar / Beralih Akun',
                subtitle: 'Akhiri sesi saat ini',
                showDivider: false,
                destructive: true,
                onTap: () => _showAccountOptions(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIdentityCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: wfashHeaderGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: greenMid.withValues(alpha: .28),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .22),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  _initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .6,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.3,
                      ),
                    ),
                    if (userEmail.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        userEmail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xffffe8d6),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: isAdmin ? ink : Colors.white.withValues(alpha: .20),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isAdmin
                          ? Icons.verified_user_rounded
                          : Icons.shopping_bag_rounded,
                      size: 14,
                      color: isAdmin ? limeLight : Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isAdmin
                          ? 'ADMIN  •  PENGELOLA TOKO'
                          : 'PELANGGAN WFASH',
                      style: TextStyle(
                        color: isAdmin ? limeLight : Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .7,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const Text(
                'WFASH.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    this.accentColor = charcoal,
  });

  final String title;
  final String subtitle;
  final Color accentColor;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 3.5,
                  height: 14,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.only(left: 11.5),
              child: Text(
                subtitle,
                style: const TextStyle(color: muted, fontSize: 12),
              ),
            ),
          ],
        ),
      );
}

class _AdminQuickCard extends StatelessWidget {
  const _AdminQuickCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlight = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) => Material(
        color: highlight ? charcoal : paper,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: highlight ? gold.withValues(alpha: .5) : line,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: highlight
                        ? gold.withValues(alpha: .16)
                        : goldSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: highlight ? gold : charcoal,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: TextStyle(
                    color: highlight ? Colors.white : ink,
                    fontSize: 15,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: highlight ? const Color(0xffc7c1b6) : muted,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: paper,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: line),
        ),
        child: Column(children: children),
      );
}

class _ProfileLink extends StatelessWidget {
  const _ProfileLink({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.badgeText,
    this.isAdminItem = false,
    this.destructive = false,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final String? badgeText;
  final bool isAdminItem;
  final bool destructive;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconBg = destructive
        ? const Color(0xfffdecec)
        : isAdminItem
            ? goldSoft
            : sand;
    final iconFg = destructive
        ? const Color(0xffc53030)
        : charcoal;

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 20, color: iconFg),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                          color: destructive ? const Color(0xffc53030) : ink,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
                if (badgeText != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isAdminItem ? charcoal : sand,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badgeText!,
                      style: TextStyle(
                        color: isAdminItem ? gold : ink,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                const Icon(Icons.chevron_right_rounded, color: muted, size: 20),
              ],
            ),
          ),
        ),
        if (showDivider)
          const Padding(
            padding: EdgeInsets.only(left: 67, right: 14),
            child: Divider(height: 1, color: line),
          ),
      ],
    );
  }
}
