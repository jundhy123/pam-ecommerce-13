import 'package:flutter/material.dart';

import '../../../../core/motion/wfash_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/data/auth_service.dart';
import '../../data/models/fashion_product.dart';
import '../../data/repositories/demo_catalog.dart';
import '../../../cart/cart_database.dart';
import '../../../cart/cart_item.dart';
import '../../../checkout/checkout_page.dart';
import '../../data/repositories/catalog_api_service.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.product,
    required this.catalog,
    this.heroTag,
    this.onCartChanged,
  });
  final FashionProduct product;
  final DemoCatalog catalog;
  final Object? heroTag;
  final VoidCallback? onCartChanged;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _api = CatalogApiService();
  List<Map<String, dynamic>> _reviews = [];
  bool _loadingReviews = true;
  String? _reviewError;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    try {
      final reviews = await _api.getReviews(widget.product.id);
      if (!mounted) return;
      setState(() {
        _reviews = reviews;
        _loadingReviews = false;
        _reviewError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingReviews = false;
        _reviewError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Widget productImage(BuildContext context) {
    final product = widget.product;
    final isRemoteImage = Uri.tryParse(product.image)?.hasScheme == true;
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: AspectRatio(
        aspectRatio: 1.12,
        child: isRemoteImage
            ? Image.network(
                product.image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.image_not_supported_outlined),
              )
            : WfashImage('assets/images/${product.image}'),
      ),
    );
    if (widget.heroTag == null || WfashMotion.reduced(context)) return image;
    return Hero(tag: widget.heroTag!, child: image);
  }

  Future<void> writeReview() async {
    final controller = TextEditingController();
    var rating = 5;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tulis ulasan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var n = 1; n <= 5; n++)
                    IconButton(
                      tooltip: '$n bintang',
                      onPressed: () => setDialogState(() => rating = n),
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
      try {
        await _api.createReview(
          widget.product.id,
          rating: rating,
          comment: controller.text.trim(),
        );
        await _loadReviews();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ulasan berhasil dikirim.')),
          );
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error.toString().replaceFirst('Exception: ', '')),
            ),
          );
        }
      }
    }
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final catalog = widget.catalog;
    return Scaffold(
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: ListenableBuilder(
          listenable: catalog,
          builder: (context, _) {
            final full = (catalog.cart[product.id] ?? 0) >= product.stock;
            return Row(
              children: [
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(54, 52),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  onPressed: full
                      ? null
                      : () async {
                          catalog.addToCart(product.id);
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
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Produk ditambahkan ke keranjang'),
                            ),
                          );
                        },
                  child: const Icon(Icons.add_shopping_cart_rounded, size: 21),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: WfashGradientButton(
                    label: product.stock <= 0 ? 'Stok Habis' : 'Beli Langsung',
                    onPressed: product.stock <= 0
                        ? null
                        : () => Navigator.push(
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
                            ),
                  ),
                ),
              ],
            );
          },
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
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              product.description,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 20),
            const Divider(color: line),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Ulasan',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                ),
                const Icon(Icons.star_rounded, color: charcoal),
                Text(product.rating.toStringAsFixed(1)),
              ],
            ),
            if (_loadingReviews)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(),
              )
            else if (_reviewError != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text('Ulasan belum dapat dimuat: $_reviewError'),
              )
            else if (_reviews.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Belum ada ulasan untuk produk ini.'),
              ),
            for (final review in _reviews)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  child: Icon(Icons.person_outline),
                ),
                title: Text(review['user']?['name']?.toString() ?? 'Pelanggan'),
                subtitle: Text(review['comment']?.toString() ?? ''),
                trailing: Text('★ ${review['rating']}'),
              ),
            OutlinedButton.icon(
              onPressed: _loadingReviews ? null : writeReview,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Tulis ulasan'),
            ),
          ],
        ),
      ),
    ),
  );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      '$label · $value',
      style: const TextStyle(color: ink, fontWeight: FontWeight.w600),
    ),
  );
}
