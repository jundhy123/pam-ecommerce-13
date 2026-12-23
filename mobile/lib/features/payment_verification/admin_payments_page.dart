import 'package:flutter/material.dart';
import '../cart/cart_page.dart' show rupiah;
import '../checkout/order_service.dart';

class AdminPaymentsPage extends StatefulWidget {
  const AdminPaymentsPage({super.key});

  @override
  State<AdminPaymentsPage> createState() => _AdminPaymentsPageState();
}

class _AdminPaymentsPageState extends State<AdminPaymentsPage> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = OrderService.pendingPayments();
  }

  void _reload() => setState(() => _future = OrderService.pendingPayments());

  Future<void> _decide(int id, bool approve) async {
    String? note;
    if (!approve) {
      note = await _askNote();
      if (note == null) return;
    }
    try {
      await OrderService.verify(id, approve, note: note);
      _reload();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', ''))));
    }
  }

  Future<String?> _askNote() {
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Alasan penolakan'),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () {
                if (c.text.trim().isNotEmpty) {
                  Navigator.pop(context, c.text.trim());
                }
              },
              child: const Text('Tolak pembayaran')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verifikasi pembayaran')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (_, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('${snap.error}'));
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(child: Text('Tidak ada pembayaran menunggu'));
          }
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (_, i) {
                final p = list[i];
                final order = p['order'] as Map<String, dynamic>;
                return Card(
                  margin: const EdgeInsets.all(12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              'Pesanan #${order['id']}  -  ${rupiah(order['total'] as int)}',
                              style: Theme.of(context).textTheme.titleMedium),
                          Text('${p['bank_name']} a.n. ${p['sender_name']}'),
                          const SizedBox(height: 8),
                          Image.network(p['proof_url'] as String,
                              height: 220,
                              errorBuilder: (_, __, ___) =>
                                  const Text('Gambar gagal dimuat')),
                          const SizedBox(height: 8),
                          Row(children: [
                            Expanded(
                                child: OutlinedButton(
                                    onPressed: () =>
                                        _decide(p['id'] as int, false),
                                    child: const Text('Tolak'))),
                            const SizedBox(width: 12),
                            Expanded(
                                child: FilledButton(
                                    onPressed: () =>
                                        _decide(p['id'] as int, true),
                                    child: const Text('Setujui'))),
                          ]),
                        ]),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}