
import 'package:flutter/material.dart';
import 'cart_database.dart';
import 'cart_item.dart';
import '../checkout/checkout_page.dart';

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
    await CartDatabase.instance.updateQty(
      widget.userId,
      item.productId,
      qty,
    );

    await loadCart();
  }

  Future<void> deleteItem(CartItem item) async {
    await CartDatabase.instance.remove(
      widget.userId,
      item.productId,
    );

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
        title: const Text('Keranjang Belanja'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? const Center(
                  child: Text(
                    'Keranjang masih kosong',
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final item in items)
                      Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(rupiah(item.price)),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () =>
                                        changeQty(item, item.qty - 1),
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                    ),
                                  ),
                                  Text('${item.qty}'),
                                  IconButton(
                                    onPressed: () =>
                                        changeQty(item, item.qty + 1),
                                    icon: const Icon(
                                      Icons.add_circle_outline,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    rupiah(item.subtotal),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => deleteItem(item),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Belanja',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          rupiah(total),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
      bottomNavigationBar: items.isEmpty || loading
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: checkout,
                    child: const Text('Lanjut ke Checkout'),
                  ),
                ),
              ),
            ),
    );
  }
}
