import 'package:flutter/material.dart';

import '../../../onboarding/presentation/widgets/mascot_login_header.dart';
import '../../../../core/theme/glass_surface.dart';
import '../../data/models/fashion_product.dart';
import '../../data/repositories/demo_catalog.dart';
import 'catalog_screen.dart';
import 'management_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.catalog, required this.onCart});
  final DemoCatalog catalog;
  final VoidCallback onCart;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      title: const Text('Profil'),
      actions: [
        IconButton(
          tooltip: 'Keranjang',
          onPressed: onCart,
          icon: const Icon(Icons.shopping_bag_outlined),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
      children: [
        Container(
          height: 148,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff30243e), Color(0xff614779)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white70),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                right: 8,
                bottom: 0,
                width: 112,
                height: 136,
                child: Image.asset(
                  'assets/mascot/expressions/normal.png',
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
              Positioned(
                left: 18,
                top: 12,
                bottom: 12,
                right: 120,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'WFASH  /  PROFIL',
                      style: TextStyle(
                        color: Color(0xffead5ad),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Akun WFASH',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Mode demo',
                      style: TextStyle(color: Color(0xffe8dff2)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _ProfileLink(
          icon: Icons.favorite_border_rounded,
          label: 'Favorit',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(
                  title: const Text('Favorit'),
                  actions: [
                    IconButton(
                      tooltip: 'Keranjang',
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CartScreen(catalog: catalog),
                        ),
                      ),
                      icon: const Icon(Icons.shopping_bag_outlined),
                    ),
                  ],
                ),
                body: SafeArea(
                  child: CatalogScreen(catalog: catalog, favoritesOnly: true),
                ),
              ),
            ),
          ),
        ),
        _ProfileLink(
          icon: Icons.shopping_bag_outlined,
          label: 'Keranjang',
          onTap: onCart,
        ),
        _ProfileLink(
          icon: Icons.tune_rounded,
          label: 'Kelola koleksi',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('Kelola koleksi')),
                body: SafeArea(child: ManagementScreen(catalog: catalog)),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _ProfileLink extends StatelessWidget {
  const _ProfileLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    leading: Icon(icon, color: wfashAccent),
    title: Text(
      label,
      style: const TextStyle(fontWeight: FontWeight.w600, color: wfashText),
    ),
    trailing: const Icon(Icons.chevron_right_rounded, color: mascotPurple),
    onTap: onTap,
  );
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.catalog});
  final DemoCatalog catalog;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Keranjang')),
    body: ListenableBuilder(
      listenable: catalog,
      builder: (context, _) {
        final items = catalog.products
            .where((p) => catalog.cart.containsKey(p.id))
            .toList();
        if (items.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 48,
                    color: mascotPurple,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Keranjang masih kosong',
                    style: TextStyle(
                      color: mascotNavy,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text('Buka detail produk untuk menambahkannya.'),
                ],
              ),
            ),
          );
        }
        final total = items.fold<int>(
          0,
          (sum, p) => sum + p.price * catalog.cart[p.id]!,
        );
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (final p in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/${p.image}',
                        width: 76,
                        height: 90,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            style: const TextStyle(
                              color: mascotNavy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(rupiah(p.price)),
                          Row(
                            children: [
                              IconButton(
                                tooltip: 'Kurangi ${p.name}',
                                onPressed: () => catalog.removeFromCart(p.id),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('${catalog.cart[p.id]}'),
                              IconButton(
                                tooltip: 'Tambah ${p.name}',
                                onPressed: catalog.cart[p.id]! >= p.stock
                                    ? null
                                    : () => catalog.addToCart(p.id),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(),
            Text(
              'Subtotal  ${rupiah(total)}',
              style: const TextStyle(
                color: mascotNavy,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Keranjang tersimpan selama sesi demo ini.',
              style: TextStyle(color: Color(0xff625c70)),
            ),
          ],
        );
      },
    ),
  );
}
