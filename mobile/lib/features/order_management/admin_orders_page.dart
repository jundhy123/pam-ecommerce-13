import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/wfash_popup.dart';
import '../cart/cart_page.dart' show rupiah;
import '../order_history/data/order_workflow_service.dart';
import '../order_history/order_tracking_map_page.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  final _service = OrderWorkflowService();
  String? _statusFilter;
  late Future<List<Map<String, dynamic>>> _orders;

  static const _filters = <(String?, String)>[
    (null, 'Semua'),
    ('Menunggu Pembayaran', 'Belum Bayar'),
    ('Menunggu Verifikasi', 'Verifikasi'),
    ('Diproses', 'Diproses'),
    ('Dikirim', 'Dikirim'),
    ('Selesai', 'Selesai'),
    ('Dibatalkan', 'Batal'),
  ];

  @override
  void initState() {
    super.initState();
    _orders = _service.adminOrders();
  }

  void _reload() {
    setState(() => _orders = _service.adminOrders(status: _statusFilter));
  }

  List<String> _nextStatuses(String current) => switch (current) {
        'Menunggu Pembayaran' => ['Dibatalkan'],
        'Menunggu Verifikasi' => ['Diproses', 'Dibatalkan'],
        'Diproses' => ['Dikirim', 'Dibatalkan'],
        'Dikirim' => ['Selesai'],
        _ => const [],
      };

  Future<void> _changeStatus(Map<String, dynamic> order, String next) async {
    String? trackingNumber;
    if (next == 'Dikirim') {
      trackingNumber = await showWfashInputPopup(
        context: context,
        title: 'Kirim Pesanan #${order['id']}',
        subtitle: 'Kurir ${order['courier']} — masukkan nomor resi pengiriman',
        label: 'Nomor Resi',
        hint: 'Contoh: JNE1234567890',
        confirmLabel: 'Kirim Paket',
        icon: Icons.local_shipping_outlined,
      );
      if (trackingNumber == null) return;
    }

    try {
      await _service.updateOrderStatus(
        order['id'] as int,
        status: next,
        trackingNumber: trackingNumber,
      );
      _reload();
      if (!mounted) return;
      await showWfashFeedback(
        context: context,
        title: 'Status Diperbarui',
        message: next == 'Dikirim'
            ? 'Pesanan #${order['id']} telah dikirim dengan resi $trackingNumber.'
            : 'Status pesanan #${order['id']} diubah menjadi "$next".',
        tone: next == 'Dibatalkan'
            ? WfashPopupTone.warning
            : WfashPopupTone.success,
      );
    } catch (error) {
      if (!mounted) return;
      await showWfashFeedback(
        context: context,
        title: 'Gagal Memperbarui',
        message: error.toString().replaceFirst('Exception: ', ''),
        tone: WfashPopupTone.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Row(
            children: [
              Text('Kelola Pesanan'),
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
        body: Column(
          children: [
            SizedBox(
              height: 52,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final f = _filters[i];
                  final selected = _statusFilter == f.$1;
                  return ChoiceChip(
                    label: Text(f.$2),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: charcoal,
                    backgroundColor: paper,
                    labelStyle: TextStyle(
                      color: selected ? gold : ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                    side: BorderSide(color: selected ? charcoal : line),
                    onSelected: (_) {
                      setState(() {
                        _statusFilter = f.$1;
                        _orders = _service.adminOrders(status: f.$1);
                      });
                    },
                  );
                },
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _orders,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline_rounded, size: 42, color: muted),
                            const SizedBox(height: 10),
                            Text(
                              snapshot.error.toString().replaceFirst('Exception: ', ''),
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: muted),
                            ),
                            const SizedBox(height: 14),
                            FilledButton(
                              onPressed: _reload,
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  final orders = snapshot.data ?? [];
                  if (orders.isEmpty) {
                    return const Center(
                      child: Text(
                        'Belum ada pesanan pada status ini.',
                        style: TextStyle(color: muted),
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async => _reload(),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                      itemCount: orders.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) =>
                          _orderCard(orders[index], index),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );

  Widget _orderCard(Map<String, dynamic> order, int index) {
    final customer = order['customer'] as Map<String, dynamic>?;
    final items = order['items'] as List? ?? const [];
    final status = order['status']?.toString() ?? '';
    final allowed = _nextStatuses(status);

    return WfashElevatedCard(
      index: index,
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
              OrderStatusBadge(status: status, compact: true),
            ],
          ),
          if (customer != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person_outline_rounded, size: 16, color: muted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${customer['name']} · ${customer['email']}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          Text(
            'Kurir ${order['courier']} · ${rupiah((order['total'] as num? ?? 0).toInt())}',
            style: const TextStyle(
              color: ink,
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Alamat: ${order['shipping_address'] ?? '-'}',
            style: const TextStyle(color: muted, fontSize: 12.5),
          ),
          const Divider(height: 18),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                '• ${item['product_name']} × ${item['quantity'] ?? item['qty'] ?? 0}',
                style: const TextStyle(color: ink, fontSize: 13),
              ),
            ),
          if (order['tracking_number'] != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: goldSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.qr_code_rounded, size: 15, color: charcoal),
                  const SizedBox(width: 6),
                  Text(
                    'Resi: ${order['tracking_number']}',
                    style: const TextStyle(
                      color: ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderTrackingMapPage(order: order),
                  ),
                ),
                icon: const Icon(Icons.map_outlined, size: 17),
                label: const Text('Lihat Peta'),
              ),
              for (final next in allowed)
                next == 'Dibatalkan'
                    ? OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xffc53030),
                          side: const BorderSide(color: Color(0xffefc5c5)),
                          minimumSize: const Size(0, 40),
                        ),
                        onPressed: () => _changeStatus(order, next),
                        child: Text(next),
                      )
                    : FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 40),
                        ),
                        onPressed: () => _changeStatus(order, next),
                        icon: Icon(
                          next == 'Dikirim'
                              ? Icons.local_shipping_outlined
                              : Icons.check_circle_outline_rounded,
                          size: 17,
                        ),
                        label: Text(
                          next == 'Dikirim' ? 'Kirim + Resi' : next,
                        ),
                      ),
            ],
          ),
        ],
      ),
    );
  }
}
