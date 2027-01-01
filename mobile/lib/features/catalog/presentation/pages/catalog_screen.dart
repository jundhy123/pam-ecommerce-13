import 'package:flutter/material.dart';

import '../../../../core/motion/wfash_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/glass_surface.dart';
import '../../data/models/fashion_product.dart';
import '../../data/repositories/demo_catalog.dart';
import 'detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    required this.catalog,
    this.favoritesOnly = false,
  });
  final DemoCatalog catalog;
  final bool favoritesOnly;
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String category = 'Semua';
  String search = '';
  String sort = 'Terbaru';
  final gridKey = GlobalKey();
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> chooseSort() async {
    final value = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Urutkan koleksi',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            for (final option in [
              'Terbaru',
              'Harga termurah',
              'Rating tertinggi',
            ])
              ListTile(
                title: Text(option),
                trailing: sort == option
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.pop(context, option),
              ),
          ],
        ),
      ),
    );
    if (value != null && mounted) setState(() => sort = value);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.catalog,
    builder: (context, _) {
      final products = widget.catalog.products.where((p) {
        return (!widget.favoritesOnly ||
                widget.catalog.favorites.contains(p.id)) &&
            (category == 'Semua' || p.category == category) &&
            (search.isEmpty ||
                '${p.name} ${p.category} ${p.color}'.toLowerCase().contains(
                  search.toLowerCase(),
                ));
      }).toList();
      if (sort == 'Harga termurah') {
        products.sort((a, b) => a.price.compareTo(b.price));
      } else if (sort == 'Rating tertinggi') {
        products.sort((a, b) => b.rating.compareTo(a.rating));
      } else {
        products.sort((a, b) => b.id.compareTo(a.id));
      }
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: charcoal,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'W',
                              style: TextStyle(
                                color: Colors.white,
                                fontFamily: 'serif',
                                fontSize: 27,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'WFASH',
                            style: TextStyle(
                              fontSize: 23,
                              color: ink,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            widget.catalog.apiConnected ? 'KATALOG API' : 'MODE DEMO',
                            style: TextStyle(
                              color: charcoal,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      if (!widget.favoritesOnly) ...[
                        _CollectionBanner(
                          onTap: () {
                            final target = gridKey.currentContext;
                            if (target != null) {
                              Scrollable.ensureVisible(
                                target,
                                duration: const Duration(milliseconds: 350),
                                alignment: .05,
                              );
                            }
                          },
                        ),
                        const SizedBox(height: 20),
                      ],
                      TextField(
                        controller: searchController,
                        onChanged: (value) =>
                            setState(() => search = value.trim()),
                        decoration: InputDecoration(
                          hintText: 'Cari nama atau kategori',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: charcoal,
                          ),
                          suffixIcon: search.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Hapus pencarian',
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    searchController.clear();
                                    setState(() => search = '');
                                  },
                                ),
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 42,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.catalog.categories.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final name = index == 0
                          ? 'Semua'
                          : widget.catalog.categories[index - 1];
                      final selected = category == name;
                      return ChoiceChip(
                        label: Text(name),
                        selected: selected,
                        showCheckmark: false,
                        backgroundColor: Colors.white,
                        selectedColor: charcoal,
                        side: BorderSide(color: selected ? charcoal : line),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : ink,
                          fontWeight: FontWeight.w600,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                        onSelected: (_) => setState(() => category = name),
                      );
                    },
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    key: gridKey,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.favoritesOnly
                                  ? 'Favorit kamu'
                                  : 'Koleksi fashion',
                              style: const TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.9,
                                color: ink,
                              ),
                            ),
                            Text(
                              '${products.length} produk',
                              style: TextStyle(
                                color: ink.withValues(alpha: .65),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: chooseSort,
                        icon: const Icon(Icons.swap_vert_rounded, size: 19),
                        label: const Text('Urutkan'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: charcoal,
                          side: const BorderSide(color: line),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (products.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(36),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.manage_search_rounded,
                          size: 44,
                          color: charcoal,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.favoritesOnly &&
                                  widget.catalog.favorites.isEmpty
                              ? 'Belum ada favorit. Ketuk ikon hati pada produk di Koleksi.'
                              : 'Produk tidak ditemukan. Coba kategori atau kata kunci lain.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 290,
                      mainAxisExtent: 285,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 18,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) => ProductTile(
                      product: products[index],
                      favorite: widget.catalog.favorites.contains(
                        products[index].id,
                      ),
                      onFavorite: () =>
                          widget.catalog.toggleFavorite(products[index].id),
                      onOpen: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailScreen(
                            product: products[index],
                            catalog: widget.catalog,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _CollectionBanner extends StatelessWidget {
  const _CollectionBanner({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: Container(
      color: charcoal,
      height: 178,
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 4, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'KOLEKSI PILIHAN',
                    style: TextStyle(
                      color: gold,
                      fontSize: 10,
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Gaya Harian',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'serif',
                        fontSize: 31,
                        height: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(20),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              'Lihat koleksi',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          SizedBox(width: 5),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: gold,
                            size: 17,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: SizedBox.expand(
              child: Image.asset(
                'assets/images/fashion.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.product,
    required this.favorite,
    required this.onFavorite,
    required this.onOpen,
    this.heroTag,
  });
  final FashionProduct product;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onOpen;
  final Object? heroTag;

  Widget productImage(BuildContext context) {
    final imageUrl = product.image;
    final isRemoteImage = Uri.tryParse(imageUrl)?.hasScheme == true;
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: const Color(0xffe6e5de),
        child: InkWell(
          onTap: onOpen,
          child: isRemoteImage
              ? Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.image_not_supported_outlined),
                )
              : WfashImage('assets/images/$imageUrl'),
        ),
      ),
    );
    if (heroTag == null || WfashMotion.reduced(context)) return image;
    return Hero(tag: heroTag!, child: image);
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: paper,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    productImage(context),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Material(
                        color: Colors.white.withValues(alpha: .92),
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: favorite
                              ? 'Hapus dari favorit'
                              : 'Tambahkan ke favorit',
                          onPressed: onFavorite,
                          icon: Icon(
                            favorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: favorite ? const Color(0xffc53030) : charcoal,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: onOpen,
                child: Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${product.category} · ${product.size}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: muted),
                    ),
                  ),
                  const Icon(Icons.star_rounded, size: 15, color: gold),
                  const SizedBox(width: 2),
                  Text(
                    product.rating.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                rupiah(product.price),
                style: const TextStyle(
                  fontSize: 15.5,
                  color: ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      );
}
