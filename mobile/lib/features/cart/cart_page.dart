import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../checkout/checkout_page.dart';
import 'cart_database.dart';
import 'cart_item.dart';

String rupiah(int value) {
  final digits = value.toString();
  final result = StringBuffer();

  for (int i = 0; i < digits.length; i++) {
    result.write(digits[i]);
    final remaining = digits.length - i - 1;
    if (remaining > 0 && remaining % 3 == 0) {
      result.write('.');
    }
  }

  return 'Rp$result';
}

class CartPage extends StatefulWidget {
  final String userId;

  const CartPage({
    super.key,
    required this.userId,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<CartItem> items = [];
  bool loading = true;

  int get total => items.fold(0, (sum, item) => sum + item.subtotal);
  int get totalQty => items.fold(0, (sum, item) => sum + item.qty);

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  Future<void> loadCart() async {
    final data = await CartDatabase.instance.getItems(widget.userId);
    if (!mounted) return;
    setState(() {
      items = data;
      loading = false;
    });
  }

  Future<void> changeQty(CartItem item, int qty) async {
    if (qty <= 0) {
      await deleteItem(item);
      return;
    }
    await CartDatabase.instance.updateQty(widget.userId, item.productId, qty);
    await loadCart();
  }

  Future<void> deleteItem(CartItem item) async {
    await CartDatabase.instance.remove(widget.userId, item.productId);
    await loadCart();
  }

  Future<void> checkout() async {
    if (items.isEmpty) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutPage(
          userId: widget.userId,
          items: List<CartItem>.from(items),
        ),
      ),
    );

    await loadCart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          items.isEmpty ? 'Keranjang Belanja' : 'Keranjang ($totalQty)',
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            color: sand,
                            shape: BoxShape.circle,
                            border: Border.all(color: line),
                          ),
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            size: 36,
                            color: muted,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Keranjang masih kosong',
                          style: TextStyle(
                            color: ink,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Pilih koleksi favoritmu dan tambahkan ke keranjang. Data tersimpan otomatis secara offline.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: muted, height: 1.45),
                        ),
                        const SizedBox(height: 22),
                        FilledButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Mulai Belanja'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: tintPeach,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.local_shipping_rounded,
                                  size: 18, color: paprikaDeep),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  total >= 250000
                                      ? 'Selamat! Kamu mendapat promo gratis ongkir'
                                      : 'Tambah ${rupiah(250000 - total)} lagi untuk gratis ongkir',
                                  style: const TextStyle(
                                    color: cocoa,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(
                                begin: 0,
                                end: (total / 250000).clamp(0.0, 1.0),
                              ),
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOutCubic,
                              builder: (_, v, __) => LinearProgressIndicator(
                                minHeight: 7,
                                backgroundColor: Colors.white.withValues(alpha: .7),
                                color: terracotta,
                                value: v,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (final item in items)
                      Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: sand,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.checkroom_rounded,
                                      color: charcoal,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: const TextStyle(
                                            color: ink,
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          rupiah(item.price),
                                          style: const TextStyle(
                                            color: muted,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Hapus',
                                    onPressed: () => deleteItem(item),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: Color(0xffc53030),
                                      size: 21,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 20),
                              Row(
                                children: [
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: sand,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          onPressed: () =>
                                              changeQty(item, item.qty - 1),
                                          icon: const Icon(
                                            Icons.remove_rounded,
                                            size: 18,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                          ),
                                          child: Text(
                                            '${item.qty}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          onPressed: () =>
                                              changeQty(item, item.qty + 1),
                                          icon: const Icon(
                                            Icons.add_rounded,
                                            size: 18,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text(
                                        'Subtotal',
                                        style: TextStyle(
                                          color: muted,
                                          fontSize: 11,
                                        ),
                                      ),
                                      Text(
                                        rupiah(item.subtotal),
                                        style: const TextStyle(
                                          color: ink,
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
      bottomNavigationBar: items.isEmpty || loading
          ? null
          : Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              decoration: const BoxDecoration(
                color: paper,
                border: Border(top: BorderSide(color: line)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Belanja',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                          Text(
                            rupiah(total),
                            style: const TextStyle(
                              color: ink,
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    FilledButton.icon(
                      onPressed: checkout,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: const Text('Checkout'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
