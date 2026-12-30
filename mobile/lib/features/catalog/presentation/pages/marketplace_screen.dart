import 'package:flutter/material.dart';

import '../../../../core/motion/wfash_motion.dart';
import '../../../../core/theme/glass_surface.dart';
import '../../data/repositories/demo_catalog.dart';
import 'catalog_screen.dart' show ProductTile;
import 'detail_screen.dart';

class FashionStyle {
  const FashionStyle(this.name, this.image, this.color);
  final String name;
  final String image;
  final Color color;
  String get asset => 'assets/images/$image';
}

const fashionStyles = [
  FashionStyle('Y2K', 'denim.jpg', Color(0xff55416f)),
  FashionStyle('Streetwear', 'hoodie.jpg', Color(0xff463951)),
  FashionStyle('Casual', 'tee.jpg', Color(0xff534763)),
  FashionStyle('Formal', 'shirt.jpg', Color(0xff38384d)),
  FashionStyle('Sporty', 'basic.jpg', Color(0xff374b63)),
  FashionStyle('Minimalist', 'fashion.jpg', Color(0xff534653)),
];

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({
    super.key,
    required this.catalog,
    required this.onCart,
    required this.onSearch,
    this.discover = false,
    this.searchFocus,
  });
  final DemoCatalog catalog;
  final VoidCallback onCart;
  final VoidCallback onSearch;
  final bool discover;
  final FocusNode? searchFocus;

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final Object heroScope = Object();
  final query = TextEditingController();
  final resultsKey = GlobalKey();
  final homeFeatureKey = GlobalKey();
  FashionStyle? style;
  String? category;
  String search = '';

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  void selectStyle(FashionStyle? value) {
    FocusScope.of(context).unfocus();
    setState(() {
      style = value;
      category = null;
    });
    if (widget.discover) {
      revealResults();
    } else if (value != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final target = homeFeatureKey.currentContext;
        if (target != null) {
          Scrollable.ensureVisible(
            target,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 350),
            curve: Curves.easeInOutSine,
            alignment: .02,
          );
        }
      });
    }
  }

  void selectCategory(String value) {
    FocusScope.of(context).unfocus();
    setState(() {
      category = value;
      style = null;
    });
    revealResults();
  }

  void revealResults() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = resultsKey.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 350),
          curve: Curves.easeInOutSine,
          alignment: .02,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.catalog,
    builder: (context, _) {
      final products = widget.catalog.products.where((p) {
        final matchesText =
            search.isEmpty ||
            '${p.name} ${p.category} ${p.style} ${p.color}'
                .toLowerCase()
                .contains(search.toLowerCase());
        return matchesText &&
            (style == null || p.style == style!.name) &&
            (category == null || p.category == category);
      }).toList()..sort((a, b) => b.id.compareTo(a.id));
      final count = widget.catalog.cart.values.fold<int>(0, (a, b) => a + b);
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              MarketplaceHeader(
                count: count,
                onCart: widget.onCart,
                onSearch: widget.onSearch,
                controller: widget.discover ? query : null,
                focusNode: widget.searchFocus,
                onChanged: (value) => setState(() {
                  search = value.trim();
                  style = null;
                  category = null;
                }),
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!widget.discover) ...[
                              const StaggerIn(
                                index: 0,
                                child: Text(
                                  'Selamat datang di WFASH',
                                  style: TextStyle(
                                    color: wfashText,
                                    fontSize: 23,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -.6,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Temukan koleksi fashion sesuai gayamu.',
                                style: TextStyle(color: Color(0xff625c70)),
                              ),
                              const SizedBox(height: 16),
                              StyleFeature(key: homeFeatureKey, style: style),
                              const SizedBox(height: 22),
                            ] else if (search.isEmpty) ...[
                              const SectionTitle('Temukan koleksi'),
                              const SizedBox(height: 12),
                              _CategoryGrid(
                                categories: widget.catalog.categories,
                                selected: category,
                                onSelected: selectCategory,
                              ),
                              const SizedBox(height: 22),
                            ],
                            if (search.isEmpty) ...[
                              SectionTitle(
                                widget.discover ? 'Gaya fashion' : 'Pilih gaya',
                              ),
                              const SizedBox(height: 10),
                              if (widget.discover)
                                _StyleGrid(
                                  selected: style,
                                  onSelected: selectStyle,
                                )
                              else
                                _StyleRail(
                                  selected: style,
                                  onSelected: selectStyle,
                                ),
                              const SizedBox(height: 14),
                            ],
                            if (widget.discover && style != null) ...[
                              StyleFeature(key: resultsKey, style: style),
                              const SizedBox(height: 16),
                            ],
                            AnimatedSize(
                              duration: WfashMotion.duration(
                                context,
                                WfashMotion.standard,
                              ),
                              curve: WfashMotion.curve,
                              alignment: Alignment.topLeft,
                              child: style == null && category == null
                                  ? const SizedBox.shrink()
                                  : Wrap(
                                      spacing: 8,
                                      children: [
                                        if (style != null)
                                          InputChip(
                                            label: Text(style!.name),
                                            onDeleted: () => selectStyle(null),
                                          ),
                                        if (category != null)
                                          InputChip(
                                            label: Text(category!),
                                            onDeleted: () =>
                                                setState(() => category = null),
                                          ),
                                      ],
                                    ),
                            ),
                            SectionTitle(
                              style != null
                                  ? 'Koleksi ${style!.name}'
                                  : category ??
                                        (widget.discover
                                            ? 'Hasil pencarian'
                                            : 'Item populer'),
                              key: widget.discover && style != null
                                  ? null
                                  : resultsKey,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                RollingValue(
                                  value: products.length,
                                  style: const TextStyle(
                                    color: Color(0xff625c70),
                                    fontSize: 13,
                                  ),
                                ),
                                const Text(
                                  ' produk',
                                  style: TextStyle(
                                    color: Color(0xff625c70),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                          ],
                        ),
                      ),
                    ),
                    if (products.isEmpty)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text(
                            'Produk belum ditemukan. Coba gaya atau kata kunci lain.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 112),
                        sliver: SliverGrid.builder(
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 290,
                                mainAxisExtent: 285,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 18,
                              ),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final p = products[index];
                            final tile = ProductTile(
                              product: p,
                              heroTag: (heroScope, p.id),
                              favorite: widget.catalog.favorites.contains(p.id),
                              onFavorite: () =>
                                  widget.catalog.toggleFavorite(p.id),
                              onOpen: () => Navigator.push(
                                context,
                                WfashPageRoute(
                                  context: context,
                                  builder: (_) => DetailScreen(
                                    product: p,
                                    catalog: widget.catalog,
                                    heroTag: (heroScope, p.id),
                                  ),
                                ),
                              ),
                            );
                            return index < 4
                                ? StaggerIn(index: index + 1, child: tile)
                                : tile;
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class MarketplaceHeader extends StatelessWidget {
  const MarketplaceHeader({
    super.key,
    required this.count,
    required this.onCart,
    required this.onSearch,
    this.controller,
    this.focusNode,
    this.onChanged,
  });
  final int count;
  final VoidCallback onCart;
  final VoidCallback onSearch;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
    child: GlassSurface(
      radius: 26,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 4, 4, 4),
        child: Row(
          children: [
            Expanded(
              child: controller == null
                  ? Material(
                      color: Color(0xffeee7f6),
                      borderRadius: BorderRadius.circular(24),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: onSearch,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 13,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search_rounded,
                                color: wfashAccent,
                                size: 21,
                              ),
                              SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  'Cari produk atau gaya',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Color(0xff625c70)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : TextField(
                      controller: controller,
                      focusNode: focusNode,
                      onChanged: onChanged,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Cari produk atau gaya',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: wfashAccent,
                        ),
                        suffixIcon: controller!.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Hapus pencarian',
                                onPressed: () {
                                  controller!.clear();
                                  onChanged?.call('');
                                },
                                icon: const Icon(Icons.close_rounded),
                              ),
                        filled: true,
                        fillColor: Color(0xffeee7f6),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 5),
            IconButton(
              tooltip: 'Keranjang',
              onPressed: onCart,
              icon: Badge(
                isLabelVisible: count > 0,
                label: RollingValue(value: count),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: wfashText,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: wfashText,
      fontSize: 21,
      fontWeight: FontWeight.w800,
      letterSpacing: -.5,
    ),
  );
}

class StyleFeature extends StatelessWidget {
  const StyleFeature({super.key, this.style});
  final FashionStyle? style;
  @override
  Widget build(BuildContext context) => MotionSwap(
    child: Container(
      key: ValueKey(style?.name ?? 'home'),
      height: 184,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: style?.color ?? const Color(0xff40344e),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: .8)),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CollectionParallax(
            child: WfashImage(
              style?.asset ?? 'assets/images/fashion.jpg',
              alignment: Alignment.centerRight,
              excludeFromSemantics: true,
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xff30253e),
                  Color(0xf032263f),
                  Color(0x0032263f),
                ],
                stops: [0, .44, 1],
              ),
            ),
          ),
          Positioned(
            left: 20,
            top: 15,
            bottom: 15,
            right: 70,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'WFASH / STYLE EDIT',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xffead5ad),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  style?.name ?? 'Koleksi WFASH',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'serif',
                    fontSize: 29,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  style == null
                      ? 'Fashion untuk gaya harian'
                      : 'Koleksi gaya terpilih',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xfff0eaf5),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _StyleCard extends StatelessWidget {
  const _StyleCard({
    required this.style,
    required this.selected,
    required this.onTap,
  });
  final FashionStyle style;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => MotionPress(
    child: AnimatedContainer(
      duration: WfashMotion.duration(context, WfashMotion.standard),
      curve: WfashMotion.curve,
      decoration: BoxDecoration(
        color: style.color,
        borderRadius: BorderRadius.circular(selected ? 24 : 16),
        border: Border.all(
          color: selected ? const Color(0xffe6c889) : Colors.white,
          width: 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              WfashImage(style.asset, excludeFromSemantics: true),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x332a2035),
                      Color(0x992a2035),
                      Color(0xe62a2035),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    style.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'serif',
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _StyleRail extends StatelessWidget {
  const _StyleRail({required this.selected, required this.onSelected});
  final FashionStyle? selected;
  final ValueChanged<FashionStyle?> onSelected;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 134,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: fashionStyles.length,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (_, i) => SizedBox(
        width: 132,
        child: _StyleCard(
          style: fashionStyles[i],
          selected: selected == fashionStyles[i],
          onTap: () => onSelected(
            selected == fashionStyles[i] ? null : fashionStyles[i],
          ),
        ),
      ),
    ),
  );
}

class _StyleGrid extends StatelessWidget {
  const _StyleGrid({required this.selected, required this.onSelected});
  final FashionStyle? selected;
  final ValueChanged<FashionStyle?> onSelected;
  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 180,
      mainAxisExtent: 144,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
    ),
    itemCount: fashionStyles.length,
    itemBuilder: (_, i) => _StyleCard(
      style: fashionStyles[i],
      selected: selected == fashionStyles[i],
      onTap: () =>
          onSelected(selected == fashionStyles[i] ? null : fashionStyles[i]),
    ),
  );
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.categories,
    required this.selected,
    required this.onSelected,
  });
  final List<String> categories;
  final String? selected;
  final ValueChanged<String> onSelected;
  static const images = {
    'Kaos': 'tee.jpg',
    'Kemeja': 'shirt.jpg',
    'Hoodie': 'hoodie.jpg',
    'Denim': 'denim.jpg',
    'Jaket': 'fashion.jpg',
  };
  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      childAspectRatio: 2.15,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
    ),
    itemCount: categories.length,
    itemBuilder: (_, i) {
      final name = categories[i];
      final image = images[name];
      return Material(
        color: Color(0xffeee7f6),
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onSelected(name),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (image != null)
                WfashImage('assets/images/$image', excludeFromSemantics: true),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x11000000), Color(0xaa000000)],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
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
