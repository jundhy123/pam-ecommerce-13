
import 'package:flutter/material.dart';

import '../../../cart/cart_database.dart';
import '../../../cart/cart_item.dart';

import '../../../../core/motion/wfash_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/fashion_product.dart';
import '../../data/repositories/demo_catalog.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({
    super.key,
    required this.product,
    required this.catalog,
    this.heroTag,
  });

  final FashionProduct product;
  final DemoCatalog catalog;
  final Object? heroTag;

  Widget productImage(BuildContext context) {
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: AspectRatio(
        aspectRatio: 1.12,
        child: WfashImage('assets/images/${product.image}'),
      ),
    );

    if (heroTag == null || WfashMotion.reduced(context)) {
      return image;
    }

    return Hero(tag: heroTag!, child: image);
  }

  Future<void> writeReview(BuildContext context) async {
    final controller = TextEditingController();
    var rating = 5;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tulis ulasan demo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var n = 1; n <= 5; n++)
                    IconButton(
                      tooltip: '$n bintang',
                      onPressed: () =>
                          setDialogState(() => rating = n),
                      icon: Icon(
                        n <= rating
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: charcoal,
                      ),
                    ),
                ],
              ),
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Pengalaman memakai produk',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (result == true && controller.text.trim().isNotEmpty) {
      catalog.addReview(
        product.id,
        rating,
        controller.text.trim(),
      );
    }

    controller.dispose();
  }

  // Menambahkan produk ke SQLite
  Future<void> addToCart(BuildContext context) async {
    try {
      await CartDatabase.instance.add(
        wfashUserId,
        CartItem(
          productId: product.id,
          name: product.name,
          price: product.price,
          qty: 1,
        ),
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk ditambahkan ke keranjang'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menambahkan produk: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: FilledButton.icon(
          onPressed: product.stock <= 0
              ? null
              : () => addToCart(context),
          icon: const Icon(Icons.shopping_bag_outlined),
          label: Text(
            product.stock <= 0
                ? 'Stok habis'
                : 'Tambah ke keranjang',
          ),
        ),
      ),
    ),

    appBar: AppBar(
      title: const Text(
        'Detail produk',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      actions: [
        AnimatedBuilder(
          animation: catalog,
          builder: (context, _) => IconButton(
            tooltip: 'Favorit',
            onPressed: () => catalog.toggleFavorite(product.id),
            icon: Icon(
              catalog.favorites.contains(product.id)
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: charcoal,
            ),
          ),
        ),
      ],
    ),

    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            productImage(context),
            const SizedBox(height: 20),

            Text(
              product.category.toUpperCase(),
              style: const TextStyle(
                color: charcoal,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              product.name,
              style: const TextStyle(
                fontFamily: 'serif',
                fontSize: 32,
                height: 1.15,
                color: ink,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              rupiah(product.price),
              style: const TextStyle(
                color: charcoal,
                fontWeight: FontWeight.w800,
                fontSize: 24,
              ),
            ),

            const SizedBox(height: 16),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Info(label: 'Ukuran', value: product.size),
                _Info(label: 'Warna', value: product.color),
                _Info(label: 'Stok', value: '${product.stock}'),
                _Info(label: 'Berat', value: '${product.weight} g'),
              ],
            ),

            const SizedBox(height: 24),

            const Text(
              'Deskripsi',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              product.description,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 20),
            const Divider(color: line),
            const SizedBox(height: 12),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Ulasan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Icon(Icons.star_rounded, color: charcoal),
                Text('${product.rating.toStringAsFixed(1)} demo'),
              ],
            ),

            AnimatedBuilder(
              animation: catalog,
              builder: (context, _) {
                final reviews =
                    catalog.reviews[product.id] ?? [];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (reviews.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'Belum ada ulasan tambahan di sesi ini.',
                        ),
                      ),

                    for (final review in reviews)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          child: Icon(Icons.person_outline),
                        ),
                        title: Text(review),
                      ),

                    OutlinedButton.icon(
                      onPressed: () => writeReview(context),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Tulis ulasan demo'),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class _Info extends StatelessWidget {
  const _Info({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 9,
    ),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      '$label · $value',
      style: const TextStyle(
        color: ink,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
