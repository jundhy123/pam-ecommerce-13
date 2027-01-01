import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/wfash_popup.dart';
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
      note = await showWfashInputPopup(
        context: context,
        title: 'Tolak Pembayaran',
        subtitle: 'Berikan alasan agar pelanggan dapat mengunggah ulang bukti.',
        label: 'Alasan Penolakan',
        hint: 'Misal: nominal tidak sesuai / bukti buram',
        confirmLabel: 'Tolak',
        icon: Icons.cancel_outlined,
        maxLines: 2,
        destructive: true,
      );
      if (note == null) return;
    }
    try {
      await OrderService.verify(id, approve, note: note);
      _reload();
      if (!mounted) return;
      await showWfashFeedback(
        context: context,
        title: approve ? 'Pembayaran Disetujui' : 'Pembayaran Ditolak',
        message: approve
            ? 'Pesanan otomatis masuk ke status Diproses.'
            : 'Catatan alasan telah dikirim ke pelanggan.',
        tone: approve ? WfashPopupTone.success : WfashPopupTone.warning,
      );
    } catch (e) {
      if (!mounted) return;
      await showWfashFeedback(
        context: context,
        title: 'Gagal Memproses',
        message: e.toString().replaceFirst('Exception: ', ''),
        tone: WfashPopupTone.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text('Verifikasi Pembayaran'),
            SizedBox(width: 8),
            Icon(Icons.verified_user_rounded, size: 17, color: gold),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (_, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  snap.error.toString().replaceFirst('Exception: ', ''),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: muted),
                ),
              ),
            );
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.fact_check_outlined, size: 42, color: muted),
                  SizedBox(height: 10),
                  Text(
                    'Tidak ada pembayaran menunggu verifikasi.',
                    style: TextStyle(color: muted, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) {
                final p = list[i];
                final order = p['order'] as Map<String, dynamic>;
                final proofUrl = (p['proof_url'] as String).replaceFirst(
                  'http://localhost',
                  'http://10.0.2.2',
                );
                return WfashElevatedCard(
                  index: i,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Pesanan #${order['id']}',
                            style: const TextStyle(
                              color: ink,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            rupiah((order['total'] as num? ?? 0).toInt()),
                            style: const TextStyle(
                              color: ink,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${p['bank_name']} a.n. ${p['sender_name']}',
                        style: const TextStyle(color: muted, fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => showWfashPopup<void>(
                          context: context,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.network(proofUrl, fit: BoxFit.contain),
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Tutup'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            proofUrl,
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 120,
                              color: sand,
                              alignment: Alignment.center,
                              child: const Text('Gambar bukti gagal dimuat'),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xffc53030),
                                side: const BorderSide(color: Color(0xffefc5c5)),
                              ),
                              onPressed: () => _decide(p['id'] as int, false),
                              child: const Text('Tolak'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => _decide(p['id'] as int, true),
                              child: const Text('Setujui'),
                            ),
                          ),
                        ],
                      ),
                    ],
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
