import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../cart/cart_page.dart' show rupiah;
import '../checkout/order_service.dart';

class PaymentPage extends StatefulWidget {
  final Map<String, dynamic> order; // hasil POST /orders
  const PaymentPage({super.key, required this.order});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final _bank = TextEditingController();
  final _sender = TextEditingController();
  File? _proof;
  bool _loading = false;

  Future<void> _pick(ImageSource source) async {
    final x = await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (x != null) setState(() => _proof = File(x.path));
  }

  Future<void> _submit() async {
    if (_bank.text.trim().isEmpty ||
        _sender.text.trim().isEmpty ||
        _proof == null) {
      _msg('Lengkapi nama bank, nama pengirim, dan bukti transfer');
      return;
    }
    setState(() => _loading = true);
    try {
      await OrderService.uploadPayment(
        orderId: widget.order['id'] as int,
        bank: _bank.text.trim(),
        sender: _sender.text.trim(),
        proof: _proof!,
      );
      if (!mounted) return;
      _msg('Bukti terkirim. Menunggu verifikasi admin.');
      Navigator.of(context).popUntil((r) => r.isFirst);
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
    final o = widget.order;
    return Scaffold(
      appBar: AppBar(title: Text('Bayar pesanan #${o['id']}')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('Total: ${rupiah(o['total'] as int)}',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text('Bayar sebelum: ${o['pay_before']}'),
        const SizedBox(height: 24),
        TextField(
            controller: _bank,
            decoration: const InputDecoration(
                labelText: 'Nama bank', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(
            controller: _sender,
            decoration: const InputDecoration(
                labelText: 'Nama pengirim', border: OutlineInputBorder())),
        const SizedBox(height: 16),
        if (_proof != null) Image.file(_proof!, height: 220),
        Row(children: [
          Expanded(
              child: OutlinedButton.icon(
                  onPressed: () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Kamera'))),
          const SizedBox(width: 12),
          Expanded(
              child: OutlinedButton.icon(
                  onPressed: () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galeri'))),
        ]),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
              onPressed: _loading ? null : _submit,
              child: Text(_loading ? 'Mengirim...' : 'Kirim bukti transfer')),
        ),
      ),
    );
  }
}