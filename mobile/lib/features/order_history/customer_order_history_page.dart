import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/wfash_popup.dart';
import '../cart/cart_page.dart' show rupiah;
import '../catalog/data/repositories/catalog_api_service.dart';
import '../payment/payment_page.dart';
import 'data/order_workflow_service.dart';
import 'order_tracking_map_page.dart';

class CustomerOrderHistoryPage extends StatefulWidget {
  const CustomerOrderHistoryPage({super.key});

  @override
  State<CustomerOrderHistoryPage> createState() =>
      _CustomerOrderHistoryPageState();
}

class _CustomerOrderHistoryPageState extends State<CustomerOrderHistoryPage> {
  final _service = OrderWorkflowService();
  late Future<List<Map<String, dynamic>>> _orders;
  String _selectedFilter = 'Semua';

  static const _filters = [
    'Semua',
    'Menunggu Pembayaran',
    'Menunggu Verifikasi',
    'Diproses',
    'Dikirim',
    'Selesai',
    'Dibatalkan',
  ];

  @override
  void initState() {
    super.initState();
    _orders = _service.customerOrders();
  }

  void _reload() => setState(() => _orders = _service.customerOrders());

  Future<void> _openOrder(Map<String, dynamic> order) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerOrderDetailPage(order: order),
      ),
    );
    _reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Riwayat Pesanan'),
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
                itemBuilder: (context, index) {
                  final label = _filters[index];
                  final selected = _selectedFilter == label;
                  return ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : ink,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                    selectedColor: charcoal,
                    backgroundColor: paper,
                    side: BorderSide(color: selected ? charcoal : line),
                    onSelected: (_) => setState(() => _selectedFilter = label),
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
                            const Icon(Icons.error_outline_rounded, size: 40, color: muted),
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
                  final allOrders = snapshot.data ?? [];
                  final orders = _selectedFilter == 'Semua'
                      ? allOrders
                      : allOrders
                          .where((o) => o['status']?.toString() == _selectedFilter)
                          .toList();

                  if (orders.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: const BoxDecoration(
                                color: sand,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.receipt_long_outlined,
                                size: 34,
                                color: muted,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              _selectedFilter == 'Semua'
                                  ? 'Belum ada riwayat pesanan'
                                  : 'Tidak ada pesanan "$_selectedFilter"',
                              style: const TextStyle(
                                color: ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async => _reload(),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                      itemCount: orders.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        final items = order['items'] as List? ?? const [];
                        final status = order['status']?.toString() ?? '';
                        final total = (order['total'] as num? ?? 0).toInt();

                        return WfashElevatedCard(
                          index: index,
                          onTap: () => _openOrder(order),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Pesanan #${order['id']}',
                                    style: const TextStyle(
                                      color: ink,
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const Spacer(),
                                  OrderStatusBadge(
                                    status: status,
                                    compact: true,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${items.length} produk · Kurir ${order['courier'] ?? '-'}',
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 13,
                                ),
                              ),
                              const Divider(height: 20),
                              Row(
                                children: [
                                  const Text(
                                    'Total',
                                    style: TextStyle(color: muted, fontSize: 13),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    rupiah(total),
                                    style: const TextStyle(
                                      color: ink,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const Spacer(),
                                  const Text(
                                    'Lihat Detail',
                                    style: TextStyle(
                                      color: charcoal,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: charcoal,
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
            ),
          ],
        ),
      );
}

class CustomerOrderDetailPage extends StatefulWidget {
  const CustomerOrderDetailPage({super.key, required this.order});

  final Map<String, dynamic> order;

  @override
  State<CustomerOrderDetailPage> createState() =>
      _CustomerOrderDetailPageState();
}

class _CustomerOrderDetailPageState extends State<CustomerOrderDetailPage> {
  final _service = OrderWorkflowService();
  final _catalogApi = CatalogApiService();
  late Map<String, dynamic> _order;
  bool _working = false;
  bool _downloadingInvoice = false;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
  }

  bool get _canPayOrReupload {
    final status = _order['status']?.toString() ?? '';
    if (status == 'Menunggu Pembayaran') return true;
    final payments = _order['payments'] as List? ?? const [];
    if (payments.isNotEmpty) {
      final latest = payments.last;
      if (latest is Map && latest['status']?.toString() == 'rejected') {
        return true;
      }
    }
    return false;
  }

  Future<void> _goToPayment() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PaymentPage(order: _order)),
    );
    try {
      final refreshed = await _service.customerOrder(_order['id'] as int);
      if (mounted) setState(() => _order = refreshed);
    } catch (_) {}
  }

  Future<void> _confirmReceived() async {
    setState(() => _working = true);
    try {
      await _service.confirmReceived(_order['id'] as int);
      final refreshed = await _service.customerOrder(_order['id'] as int);
      if (!mounted) return;
      setState(() => _order = refreshed);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan dikonfirmasi diterima.')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _downloadInvoice() async {
    setState(() => _downloadingInvoice = true);
    try {
      final path = await _service.downloadInvoice(_order['id'] as int);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invoice dibuka. Tersimpan di: $path')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _downloadingInvoice = false);
    }
  }

  Future<void> _writeReview(int productId, String productName) async {
    final controller = TextEditingController();
    var rating = 5;
    final submit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Ulas $productName'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var n = 1; n <= 5; n++)
                    IconButton(
                      onPressed: () => setDialogState(() => rating = n),
                      icon: Icon(
                        n <= rating
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: gold,
                        size: 30,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Bagikan pengalamanmu memakai produk ini...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Kirim Ulasan'),
            ),
          ],
        ),
      ),
    );
    if (submit == true && controller.text.trim().isNotEmpty) {
      try {
        await _catalogApi.createReview(
          productId,
          rating: rating,
          comment: controller.text.trim(),
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ulasan berhasil dikirim.')),
          );
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error.toString().replaceFirst('Exception: ', '')),
            ),
          );
        }
      }
    }
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _order['items'] as List? ?? const [];
    final histories = _order['status_histories'] as List? ?? const [];
    final payments = _order['payments'] as List? ?? const [];
    final status = _order['status']?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(title: Text('Pesanan #${_order['id']}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Status Pesanan',
                        style: TextStyle(color: muted, fontSize: 12.5),
                      ),
                      const Spacer(),
                      OrderStatusBadge(status: status),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.local_shipping_outlined, size: 17, color: charcoal),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _order['tracking_number'] == null
                              ? 'Kurir: ${_order['courier']}'
                              : 'Kurir: ${_order['courier']} · Resi: ${_order['tracking_number']}',
                          style: const TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on_outlined, size: 17, color: charcoal),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${_order['shipping_address'] ?? '-'}',
                          style: const TextStyle(color: muted, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: charcoal,
              foregroundColor: gold,
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OrderTrackingMapPage(order: _order),
              ),
            ),
            icon: const Icon(Icons.map_rounded, color: gold),
            label: const Text('Lacak Posisi Paket di Peta'),
          ),
          const SizedBox(height: 12),

          if (_canPayOrReupload) ...[
            FilledButton.icon(
              onPressed: _goToPayment,
              style: FilledButton.styleFrom(backgroundColor: const Color(0xffb7791f)),
              icon: const Icon(Icons.upload_file_rounded),
              label: Text(
                status == 'Menunggu Pembayaran'
                    ? 'Bayar & Unggah Bukti Transfer'
                    : 'Unggah Ulang Bukti Transfer',
              ),
            ),
            const SizedBox(height: 14),
          ],

          const Text(
            'Item Pesanan',
            style: TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Column(
                children: [
                  for (final item in items) ...[
                    Builder(
                      builder: (_) {
                        final qty = ((item['qty'] ?? item['quantity'] ?? 0) as num).toInt();
                        final price = (item['price'] as num? ?? 0).toInt();
                        final productId = (item['product_id'] as num?)?.toInt();
                        final name = item['product_name']?.toString() ?? 'Produk';
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: const TextStyle(
                                        color: ink,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '$qty × ${rupiah(price)}',
                                      style: const TextStyle(
                                        color: muted,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    rupiah(price * qty),
                                    style: const TextStyle(
                                      color: ink,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (status == 'Selesai' && productId != null)
                                    TextButton(
                                      style: TextButton.styleFrom(
                                        visualDensity: VisualDensity.compact,
                                        padding: const EdgeInsets.symmetric(horizontal: 6),
                                      ),
                                      onPressed: () => _writeReview(productId, name),
                                      child: const Text(
                                        '★ Beri Ulasan',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                  const Divider(height: 16),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Pesanan',
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          rupiah((_order['total'] as num? ?? 0).toInt()),
                          style: const TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: _downloadingInvoice ? null : _downloadInvoice,
            icon: _downloadingInvoice
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
            label: Text(
              _downloadingInvoice ? 'Mengunduh invoice...' : 'Unduh Invoice PDF',
            ),
          ),
          const SizedBox(height: 22),

          const Text(
            'Linimasa Status',
            style: TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: histories.isEmpty
                    ? [
                        _TimelineStep(
                          title: status,
                          subtitle: 'Status terkini',
                          isLatest: true,
                          isLast: true,
                        ),
                      ]
                    : [
                        for (var i = 0; i < histories.length; i++)
                          _TimelineStep(
                            title: histories[i]['status']?.toString() ?? '',
                            subtitle: [
                              histories[i]['note']?.toString(),
                              histories[i]['created_at']?.toString(),
                            ]
                                .whereType<String>()
                                .where((v) => v.isNotEmpty)
                                .join(' · '),
                            isLatest: i == histories.length - 1,
                            isLast: i == histories.length - 1,
                          ),
                      ],
              ),
            ),
          ),

          if (payments.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              'Riwayat Pembayaran',
              style: TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            for (final payment in payments)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.payments_outlined, color: charcoal),
                  title: Text(
                    '${payment['bank_name']} · ${payment['sender_name'] ?? ''}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: (payment['note']?.toString() ?? '').isNotEmpty
                      ? Text(payment['note'].toString())
                      : null,
                  trailing: OrderStatusBadge(
                    status: payment['status']?.toString() ?? '',
                    compact: true,
                  ),
                ),
              ),
          ],

          if (status == 'Dikirim') ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _working ? null : _confirmReceived,
              icon: const Icon(Icons.inventory_2_outlined),
              label: Text(
                _working ? 'Memproses...' : 'Konfirmasi Pesanan Diterima',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.title,
    required this.subtitle,
    required this.isLatest,
    required this.isLast,
  });

  final String title;
  final String subtitle;
  final bool isLatest;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 14,
                height: 14,
                margin: const EdgeInsets.only(top: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isLatest ? gold : charcoal,
                  border: Border.all(
                    color: isLatest ? charcoal : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: line,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: ink,
                      fontWeight: isLatest ? FontWeight.w800 : FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
