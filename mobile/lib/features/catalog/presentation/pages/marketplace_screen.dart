import 'package:flutter/material.dart';

import '../../../../core/motion/wfash_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/wfash_motion_widgets.dart';
import '../../../../core/widgets/wfash_popup.dart';
import '../../../auth/data/auth_service.dart';
import '../../../cart/cart_database.dart';
import '../../../cart/cart_item.dart';
import '../../../checkout/checkout_page.dart';
import '../../../order_history/customer_order_history_page.dart';
import '../../../order_history/data/order_workflow_service.dart';
import '../../data/models/fashion_product.dart';
import '../../data/repositories/demo_catalog.dart';
import 'detail_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({
    super.key,
    required this.catalog,
    required this.onCart,
    required this.onSearch,
    this.onCartChanged,
    this.cartCount = 0,
    this.discover = false,
    this.searchFocus,
  });

  final DemoCatalog catalog;
  final VoidCallback onCart;
  final VoidCallback? onCartChanged;
  final int cartCount;
  final VoidCallback onSearch;
  final bool discover;
  final FocusNode? searchFocus;

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final Object heroScope = Object();
  final _query = TextEditingController();
  final _gridKey = GlobalKey();
  final _orderService = OrderWorkflowService();
  String? _selectedCategory;
  String _search = '';
  String _sort = 'Terbaru';
  List<Map<String, dynamic>> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      final orders = await _orderService.customerOrders();
      if (!mounted) return;
      setState(() => _notifications = orders.take(10).toList());
    } catch (_) {
      // Abaikan jika belum ada sesi / jaringan offline.
    }
  }

  String _notifTitle(String status, dynamic id) => switch (status) {
        'Menunggu Pembayaran' => 'Pesanan #$id Menunggu Pembayaran',
        'Menunggu Verifikasi' => 'Pembayaran #$id Sedang Diverifikasi',
        'Diproses' => 'Pesanan #$id Dikonfirmasi & Diproses',
        'Dikirim' => 'Pesanan #$id Sedang Diantar',
        'Selesai' => 'Pesanan #$id Telah Selesai',
        'Dibatalkan' => 'Pesanan #$id Dibatalkan',
        _ => 'Update Pesanan #$id',
      };

  String _notifSubtitle(Map<String, dynamic> order) {
    final status = order['status']?.toString() ?? '';
    final resi = order['tracking_number']?.toString();
    return switch (status) {
      'Menunggu Pembayaran' => 'Segera unggah bukti transfer agar pesanan diproses.',
      'Menunggu Verifikasi' => 'Admin sedang mengecek bukti transfer kamu.',
      'Diproses' => 'Pesanan sudah dikonfirmasi dan sedang dikemas.',
      'Dikirim' => resi != null && resi.isNotEmpty
          ? 'Paket dalam perjalanan · Resi: $resi'
          : 'Kurir sedang mengantar paket ke alamatmu.',
      'Selesai' => 'Pesanan sudah diterima. Jangan lupa beri ulasan!',
      'Dibatalkan' => 'Pesanan dibatalkan dan stok dikembalikan.',
      _ => 'Ketuk untuk melihat detail pesanan.',
    };
  }

  Future<void> _openNotifications() async {
    await _loadNotifications();
    if (!mounted) return;
    await showWfashPopup<void>(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: goldSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: oliveDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Notifikasi Pesanan',
                  style: TextStyle(
                    color: ink,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded, color: muted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_notifications.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Belum ada notifikasi pesanan saat ini.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontSize: 13.5),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _notifications.length,
                separatorBuilder: (_, __) => const Divider(height: 1, color: line),
                itemBuilder: (ctx, i) {
                  final order = _notifications[i];
                  final status = order['status']?.toString() ?? '';
                  final color = orderStatusColor(status);
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        status == 'Dikirim'
                            ? Icons.local_shipping_rounded
                            : status == 'Selesai'
                                ? Icons.check_circle_rounded
                                : Icons.receipt_long_rounded,
                        color: color,
                        size: 19,
                      ),
                    ),
                    title: Text(
                      _notifTitle(status, order['id']),
                      style: const TextStyle(
                        color: ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      _notifSubtitle(order),
                      style: const TextStyle(color: muted, fontSize: 11.5),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CustomerOrderDetailPage(order: order),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _buyNow(FashionProduct product) {
    Navigator.push(
      context,
      WfashPageRoute(
        context: context,
        builder: (_) => CheckoutPage(
          userId: AuthService.cartUserId,
          items: [
            CartItem(
              productId: product.id,
              name: product.name,
              price: product.price,
              qty: 1,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _quickAdd(FashionProduct product) async {
    widget.catalog.addToCart(product.id);
    await CartDatabase.instance.add(
      AuthService.cartUserId,
      CartItem(
        productId: product.id,
        name: product.name,
        price: product.price,
        qty: 1,
      ),
    );
    widget.onCartChanged?.call();
    if (!mounted) return;
    await showWfashFeedback(
      context: context,
      title: 'Masuk Keranjang!',
      message: '${product.name} berhasil ditambahkan ke keranjang belanja.',
      tone: WfashPopupTone.success,
      buttonLabel: 'Lanjut Belanja',
    );
  }

  void _scrollToGrid() {
    final target = _gridKey.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.catalog,
        builder: (context, _) {
          final categories = ['Semua', ...widget.catalog.categories];
          final products = widget.catalog.products.where((p) {
            final q = _search.toLowerCase();
            final matchesText = q.isEmpty ||
                '${p.name} ${p.category} ${p.color}'.toLowerCase().contains(q);
            final matchesCat = _selectedCategory == null ||
                _selectedCategory == 'Semua' ||
                p.category.toLowerCase() == _selectedCategory!.toLowerCase();
            return matchesText && matchesCat;
          }).toList();

          switch (_sort) {
            case 'Termurah':
              products.sort((a, b) => a.price.compareTo(b.price));
              break;
            case 'Terlaris':
              products.sort((a, b) => b.unitsSold.compareTo(a.unitsSold));
              break;
            default:
              products.sort((a, b) => b.id.compareTo(a.id));
          }

          return RefreshIndicator(
            color: greenMid,
            onRefresh: widget.catalog.loadFromApi,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Foodie-style Olive-to-Lime Rounded Header
                SliverToBoxAdapter(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: wfashHeaderGradient,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(30),
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.person_rounded,
                                    color: oliveDark,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on_rounded,
                                            size: 13,
                                            color: Color(0xffffe2b0),
                                          ),
                                          const SizedBox(width: 3),
                                          Text(
                                            widget.catalog.apiConnected
                                                ? 'Katalog Aktif'
                                                : 'Kirim ke',
                                            style: const TextStyle(
                                              color: Color(0xffffe8d6),
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Text(
                                        'WFASH Store · Koleksi Terbaru',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Material(
                                  color: Colors.white.withValues(alpha: .20),
                                  shape: const CircleBorder(),
                                  child: IconButton(
                                    tooltip: 'Notifikasi',
                                    onPressed: _openNotifications,
                                    icon: Badge(
                                      isLabelVisible: _notifications.isNotEmpty,
                                      backgroundColor: errorRed,
                                      label: Text('${_notifications.length}'),
                                      child: const Icon(
                                        Icons.notifications_none_rounded,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (widget.discover) ...[
                              const SizedBox(height: 14),
                              TextField(
                                controller: _query,
                                focusNode: widget.searchFocus,
                                onChanged: (v) =>
                                    setState(() => _search = v.trim()),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  hintText: 'Cari pakaian, kemeja, flanel...',
                                  prefixIcon: const Icon(
                                    Icons.search_rounded,
                                    color: greenMid,
                                  ),
                                  suffixIcon: _search.isEmpty
                                      ? null
                                      : IconButton(
                                          onPressed: () {
                                            _query.clear();
                                            setState(() => _search = '');
                                          },
                                          icon: const Icon(Icons.close_rounded),
                                        ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Promo Banner Card (only on Home)
                if (!widget.discover)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: _PromoBanner(onTap: _scrollToGrid),
                    ),
                  ),

                // Categories Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                    child: _SectionRow(
                      title: 'Kategori',
                      action: 'Lihat Semua',
                      onAction: () {
                        setState(() => _selectedCategory = 'Semua');
                        _scrollToGrid();
                      },
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 98,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        final selected =
                            (_selectedCategory ?? 'Semua').toLowerCase() ==
                                cat.toLowerCase();
                        return _CategoryTile(
                          label: cat,
                          icon: _iconForCategory(cat),
                          selected: selected,
                          onTap: () {
                            setState(() => _selectedCategory = cat);
                            _scrollToGrid();
                          },
                        );
                      },
                    ),
                  ),
                ),

                // Deals for you (Home only)
                if (!widget.discover) ...[
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 22, 20, 10),
                      child: _SectionRow(title: 'Promo Untukmu'),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 122,
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        scrollDirection: Axis.horizontal,
                        children: [
                          _DealCard(
                            label: 'POTONGAN SPESIAL',
                            headline: '30% OFF',
                            code: 'WFASH30',
                            image: 'assets/images/fashion.jpg',
                            onApply: () => showWfashFeedback(
                              context: context,
                              title: 'Voucher WFASH30',
                              message: 'Gunakan kode WFASH30 saat checkout untuk promo spesial!',
                              tone: WfashPopupTone.info,
                            ),
                          ),
                          const SizedBox(width: 12),
                          _DealCard(
                            label: 'ONGKOS KIRIM',
                            headline: 'GRATIS',
                            code: 'FREESHIP',
                            image: 'assets/images/hoodie.jpg',
                            onApply: () => showWfashFeedback(
                              context: context,
                              title: 'Voucher FREESHIP',
                              message: 'Nikmati promo pengiriman hemat minggu ini!',
                              tone: WfashPopupTone.info,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                // Best Sellers / Products Header
                SliverToBoxAdapter(
                  child: Padding(
                    key: _gridKey,
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedCategory != null &&
                                        _selectedCategory != 'Semua'
                                    ? 'Koleksi $_selectedCategory'
                                    : (widget.discover
                                        ? 'Hasil Pencarian'
                                        : 'Produk Terlaris'),
                                style: const TextStyle(
                                  color: ink,
                                  fontSize: 18.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -.3,
                                ),
                              ),
                              Text(
                                '${products.length} produk tersedia',
                                style: const TextStyle(color: muted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (v) => setState(() => _sort = v),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'Terbaru', child: Text('Terbaru')),
                            PopupMenuItem(value: 'Termurah', child: Text('Termurah')),
                            PopupMenuItem(value: 'Terlaris', child: Text('Terlaris')),
                          ],
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: paper,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: line),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _sort,
                                  style: const TextStyle(
                                    color: greenMid,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 16,
                                  color: greenMid,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if (products.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(
                        child: Text(
                          'Produk tidak ditemukan.',
                          style: TextStyle(color: muted),
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    sliver: SliverGrid.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 260,
                        mainAxisExtent: 286,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final p = products[index];
                        return _FoodieProductCard(
                          product: p,
                          index: index,
                          heroTag: (heroScope, p.id),
                          favorite: widget.catalog.favorites.contains(p.id),
                          onFavorite: () => widget.catalog.toggleFavorite(p.id),
                          onQuickAdd: () => _quickAdd(p),
                          onBuyNow: () => _buyNow(p),
                          onOpen: () async {
                            await Navigator.push(
                              context,
                              WfashPageRoute(
                                context: context,
                                builder: (_) => DetailScreen(
                                  product: p,
                                  catalog: widget.catalog,
                                  heroTag: (heroScope, p.id),
                                  onCartChanged: widget.onCartChanged,
                                ),
                              ),
                            );
                            widget.onCartChanged?.call();
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      );

  IconData _iconForCategory(String name) {
    final lower = name.toLowerCase();
    if (lower == 'semua') return Icons.grid_view_rounded;
    if (lower.contains('kaos')) return Icons.checkroom_rounded;
    if (lower.contains('kemeja') || lower.contains('formal')) {
      return Icons.business_center_outlined;
    }
    if (lower.contains('hoodie') || lower.contains('jaket')) {
      return Icons.dry_cleaning_rounded;
    }
    if (lower.contains('denim')) return Icons.accessibility_new_rounded;
    return Icons.style_rounded;
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({required this.title, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -.3,
              ),
            ),
          ),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                action!,
                style: const TextStyle(
                  color: greenMid,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      );
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
        height: 152,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [paprikaDeep, terracotta, tangerine],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: terracotta.withValues(alpha: .28),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -12,
              bottom: -10,
              top: -10,
              width: 152,
              child: Opacity(
                opacity: .92,
                child: Image.asset(
                  'assets/images/fashion.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      oliveDark.withValues(alpha: .94),
                      greenMid.withValues(alpha: .78),
                      Colors.transparent,
                    ],
                    stops: const [0, .56, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 120, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'GRATIS & CEPAT\nPENGIRIMAN!',
                    style: TextStyle(
                      color: Color(0xfffde68a),
                      fontSize: 20,
                      height: 1.08,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -.3,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Untuk semua pesanan minggu ini',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: onTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: amberAccent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'BELANJA SEKARANG',
                        style: TextStyle(
                          color: cocoa,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: 78,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(
            gradient: selected ? wfashHeaderGradient : null,
            color: selected ? null : paper,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? greenMid.withValues(alpha: .28)
                    : ink.withValues(alpha: .05),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: .22)
                      : fieldFill,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: selected ? Colors.white : oliveDark,
                  size: 22,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Colors.white : ink,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
}

class _DealCard extends StatelessWidget {
  const _DealCard({
    required this.label,
    required this.headline,
    required this.code,
    required this.image,
    required this.onApply,
  });

  final String label;
  final String headline;
  final String code;
  final String image;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) => Container(
        width: 258,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: ink,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: ink.withValues(alpha: .16),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 110,
              child: Opacity(
                opacity: .75,
                child: Image.asset(image, fit: BoxFit.cover),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [ink, ink.withValues(alpha: .88), Colors.transparent],
                    stops: const [0, .58, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xffc9d3b8),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    headline,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          code,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: onApply,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: limeAccent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'Pakai',
                            style: TextStyle(
                              color: ink,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _FoodieProductCard extends StatefulWidget {
  const _FoodieProductCard({
    required this.product,
    required this.index,
    required this.favorite,
    required this.onFavorite,
    required this.onQuickAdd,
    required this.onBuyNow,
    required this.onOpen,
    this.heroTag,
  });

  final FashionProduct product;
  final int index;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onQuickAdd;
  final VoidCallback onBuyNow;
  final VoidCallback onOpen;
  final Object? heroTag;

  @override
  State<_FoodieProductCard> createState() => _FoodieProductCardState();
}

class _FoodieProductCardState extends State<_FoodieProductCard> {
  bool _plusBounce = false;

  void _tapPlus() {
    setState(() => _plusBounce = true);
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) setState(() => _plusBounce = false);
    });
    widget.onQuickAdd();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final isRemote = Uri.tryParse(p.image)?.hasScheme == true;

    Widget img = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: isRemote
          ? Image.network(
              p.image,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, __, ___) => Container(
                color: fieldFill,
                child: const Icon(Icons.checkroom_rounded, color: muted),
              ),
            )
          : WfashImage('assets/images/${p.image}'),
    );
    if (widget.heroTag != null && !WfashMotion.reduced(context)) {
      img = Hero(tag: widget.heroTag!, child: img);
    }

    return WfashElevatedCard(
      index: widget.index,
      padding: const EdgeInsets.all(10),
      radius: 22,
      borderColor: Colors.transparent,
      onTap: widget.onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              p.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ink,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Center(
            child: Text(
              rupiah(p.price),
              style: const TextStyle(
                color: muted,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Stack(
              children: [
                img,
                Positioned(
                  top: 6,
                  right: 6,
                  child: HeartPopButton(
                    active: widget.favorite,
                    onTap: widget.onFavorite,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.star_rounded,
                size: 13,
                color: Color(0xfff59e0b),
              ),
              const SizedBox(width: 2),
              Text(
                p.rating > 0 ? p.rating.toStringAsFixed(1) : 'Baru',
                style: const TextStyle(
                  color: ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Stok ${p.stock}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: muted, fontSize: 10.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: PressableScale(
                  scale: 0.94,
                  onTap: widget.onBuyNow,
                  child: Container(
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: wfashTerracottaGradient,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'Beli',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 7),
              AnimatedScale(
                scale: _plusBounce ? .88 : 1.0,
                duration: const Duration(milliseconds: 120),
                curve: Curves.easeOutBack,
                child: Material(
                  color: amberAccent,
                  borderRadius: BorderRadius.circular(11),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(11),
                    onTap: _tapPlus,
                    child: const SizedBox(
                      width: 34,
                      height: 34,
                      child: Icon(Icons.add_shopping_cart_rounded,
                          color: cocoa, size: 17),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
