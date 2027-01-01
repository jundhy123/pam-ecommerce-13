import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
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

  static const _storeBank = 'BCA';
  static const _storeAccount = '1234567890';
  static const _storeOwner = 'WFASH Official Store';

  @override
  void dispose() {
    _bank.dispose();
    _sender.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    final x = await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (x != null) setState(() => _proof = File(x.path));
  }

  Future<void> _copy(String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) _msg('$label disalin ke clipboard.');
  }

  Future<void> _submit() async {
    if (_bank.text.trim().isEmpty ||
        _sender.text.trim().isEmpty ||
        _proof == null) {
      _msg('Lengkapi nama bank, nama pengirim, dan bukti transfer.');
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
      _msg('Bukti transfer terkirim. Menunggu verifikasi admin.');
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
    final total = (o['total'] as num? ?? 0).toInt();

    return Scaffold(
      appBar: AppBar(title: Text('Pembayaran #${o['id']}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xff111114), Color(0xff232127)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: gold.withValues(alpha: .45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TOTAL PEMBAYARAN',
                  style: TextStyle(
                    color: gold,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        rupiah(total),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Salin nominal',
                      onPressed: () => _copy('$total', 'Nominal transfer'),
                      icon: const Icon(Icons.copy_rounded, color: gold, size: 20),
                    ),
                  ],
                ),
                if (o['pay_before'] != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule_rounded, size: 15, color: Color(0xffd7d0c3)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Bayar sebelum: ${o['pay_before']}',
                          style: const TextStyle(
                            color: Color(0xffd7d0c3),
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rekening Tujuan Transfer',
                    style: TextStyle(
                      color: ink,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: goldSoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          _storeBank,
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _storeAccount,
                              style: TextStyle(
                                color: ink,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                letterSpacing: .8,
                              ),
                            ),
                            Text(
                              _storeOwner,
                              style: TextStyle(color: muted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Salin nomor rekening',
                        onPressed: () => _copy(_storeAccount, 'Nomor rekening'),
                        icon: const Icon(Icons.copy_rounded, size: 19),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          const Text(
            'Konfirmasi Transfer',
            style: TextStyle(
              color: ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _bank,
            decoration: const InputDecoration(
              labelText: 'Nama bank pengirim',
              hintText: 'Contoh: BCA, BRI, Mandiri, BNI',
              prefixIcon: Icon(Icons.account_balance_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _sender,
            decoration: const InputDecoration(
              labelText: 'Nama pemilik rekening pengirim',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: 18),

          const Text(
            'Bukti Transfer',
            style: TextStyle(
              color: ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          if (_proof != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                _proof!,
                height: 240,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 10),
          ] else
            Container(
              height: 130,
              decoration: BoxDecoration(
                color: sand,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: line),
              ),
              alignment: Alignment.center,
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.receipt_long_outlined, size: 32, color: muted),
                  SizedBox(height: 6),
                  Text(
                    'Belum ada foto bukti transfer dipilih',
                    style: TextStyle(color: muted, fontSize: 13),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _loading ? null : () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined, size: 19),
                  label: const Text('Kamera'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _loading ? null : () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined, size: 19),
                  label: const Text('Galeri'),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        decoration: const BoxDecoration(
          color: paper,
          border: Border(top: BorderSide(color: line)),
        ),
        child: SafeArea(
          top: false,
          child: FilledButton(
            onPressed: _loading ? null : _submit,
            child: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Kirim Bukti Transfer'),
          ),
        ),
      ),
    );
  }
}
