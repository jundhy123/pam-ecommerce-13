import 'package:flutter/material.dart';
import '../cart/cart_database.dart';
import '../cart/cart_item.dart';
import '../cart/cart_page.dart' show rupiah;
import '../payment/payment_page.dart';
import 'order_service.dart';

class CheckoutPage extends StatefulWidget {
  final String userId;
  final List<CartItem> items;
  const CheckoutPage({super.key, required this.userId, required this.items});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  // Harus sama dengan Order::COURIERS di server (server yang menentukan)
  static const couriers = {'JNE': 15000, 'J&T': 18000, 'SiCepat': 16000};

  final _address = TextEditingController();
  String _courier = 'JNE';
  bool _loading = false;

  int get _subtotal => widget.items.fold(0, (s, i) => s + i.subtotal);
  int get _shipping => couriers[_courier]!;

  Future<void> _submit() async {
    if (_address.text.trim().isEmpty) {
      _msg('Alamat pengiriman wajib diisi');
      return;
    }
    setState(() => _loading = true);
    try {
      final order = await OrderService.createOrder(
        items: widget.items,
        courier: _courier,
        address: _address.text.trim(),
      );
      for (final i in widget.items) {
        await CartDatabase.instance.remove(widget.userId, i.productId);
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => PaymentPage(order: order)));
    } catch (e) {
      _msg(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _msg(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        for (final i in widget.items)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(i.name),
            subtitle: Text('${i.qty} x ${rupiah(i.price)}'),
            trailing: Text(rupiah(i.subtotal)),
          ),
        const Divider(),
        TextField(
          controller: _address,
          maxLines: 3,
          decoration: const InputDecoration(
              labelText: 'Alamat pengiriman', border: OutlineInputBorder()),
        ),
        // TODO (Hanny F02): ganti dengan pilihan dari alamat tersimpan
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _courier,
          decoration: const InputDecoration(
              labelText: 'Jasa kirim', border: OutlineInputBorder()),
          items: [
            for (final e in couriers.entries)
              DropdownMenuItem(
                  value: e.key, child: Text('${e.key} (${rupiah(e.value)})'))
          ],
          onChanged: (v) => setState(() => _courier = v!),
        ),
        const SizedBox(height: 24),
        _row('Subtotal', rupiah(_subtotal)),
        _row('Ongkir', rupiah(_shipping)),
        _row('Total', rupiah(_subtotal + _shipping), bold: true),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _loading ? null : _submit,
            child: Text(_loading ? 'Memproses...' : 'Buat pesanan'),
          ),
        ),
      ),
    );
  }

  Widget _row(String l, String v, {bool bold = false}) {
    final s = TextStyle(fontWeight: bold ? FontWeight.bold : null);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(l, style: s), Text(v, style: s)]),
    );
  }
}