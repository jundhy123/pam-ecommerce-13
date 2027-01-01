import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/wfash_popup.dart';
import '../cart/cart_page.dart' show rupiah;
import '../order_history/data/order_workflow_service.dart';

int _asInt(dynamic value) {
  if (value is num) return value.toInt();
  if (value is String) return num.tryParse(value)?.toInt() ?? 0;
  return 0;
}

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final _service = OrderWorkflowService();
  late Future<(Map<String, dynamic>, List<Map<String, dynamic>>)> _data;

  @override
  void initState() {
    super.initState();
    _data = _fetch();
  }

  void _load() {
    setState(() => _data = _fetch());
  }

  Future<(Map<String, dynamic>, List<Map<String, dynamic>>)> _fetch() async {
    final results = await Future.wait<dynamic>([
      _service.adminDashboardSummary(),
      _service.adminSalesReport(),
    ]);
    return (
      results[0] as Map<String, dynamic>,
      results[1] as List<Map<String, dynamic>>,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Row(
            children: [
              Text('Dashboard Penjualan'),
              SizedBox(width: 8),
              Icon(Icons.verified_user_rounded, size: 17, color: gold),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Muat ulang',
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: FutureBuilder<(Map<String, dynamic>, List<Map<String, dynamic>>)>(
          future: _data,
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
                      const SizedBox(height: 12),
                      Text(
                        snapshot.error.toString().replaceFirst('Exception: ', ''),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: muted),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: _load,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final summary = snapshot.data!.$1;
            final report = snapshot.data!.$2;
            final statusCounts = summary['orders_by_status'] as Map? ?? {};
            final bestSellers = summary['best_sellers'] as List? ?? const [];
            final maxRevenue = report.fold<int>(
              0,
              (max, row) {
                final rev = _asInt(row['revenue']);
                return max > rev ? max : rev;
              },
            );

            return RefreshIndicator(
              onRefresh: () async => _load(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                    builder: (_, t, child) => Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset(0, (1 - t) * 16),
                        child: child,
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xff0f0f12), Color(0xff25232b)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: gold.withValues(alpha: .55)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .18),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PENDAPATAN TERKONFIRMASI',
                            style: TextStyle(
                              color: gold,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            rupiah(_asInt(summary['revenue'])),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: gold.withValues(alpha: .15),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.shopping_bag_outlined, color: gold, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  '${_asInt(summary['orders_today'])} pesanan hari ini',
                                  style: const TextStyle(
                                    color: gold,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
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
                  WfashElevatedCard(
                    index: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pesanan per Status',
                          style: TextStyle(
                            color: ink,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (statusCounts.isEmpty)
                          const Text(
                            'Belum ada data pesanan.',
                            style: TextStyle(color: muted),
                          ),
                        for (final entry in statusCounts.entries)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: [
                                OrderStatusBadge(
                                  status: entry.key.toString(),
                                  compact: true,
                                ),
                                const Spacer(),
                                Text(
                                  '${_asInt(entry.value)}',
                                  style: const TextStyle(
                                    color: ink,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  WfashElevatedCard(
                    index: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Produk Terlaris',
                          style: TextStyle(
                            color: ink,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (var i = 0; i < bestSellers.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: i == 0 ? goldSoft : sand,
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                      color: ink,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    bestSellers[i]['product_name'].toString(),
                                    style: const TextStyle(
                                      color: ink,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${_asInt(bestSellers[i]['sold'])} terjual',
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (bestSellers.isEmpty)
                          const Text(
                            'Belum ada penjualan terkonfirmasi.',
                            style: TextStyle(color: muted),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  WfashElevatedCard(
                    index: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Laporan Penjualan Harian',
                          style: TextStyle(
                            color: ink,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (report.isEmpty)
                          const Text(
                            'Belum ada data penjualan.',
                            style: TextStyle(color: muted),
                          ),
                        for (final row in report.take(30))
                          _salesRow(row, maxRevenue),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );

  Widget _salesRow(Map<String, dynamic> row, int maxRevenue) {
    final revenue = _asInt(row['revenue']);
    final orders = _asInt(row['orders']);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  row['date']?.toString() ?? '',
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                '$orders pesanan · ${rupiah(revenue)}',
                style: const TextStyle(
                  color: muted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: TweenAnimationBuilder<double>(
              tween: Tween(
                begin: 0,
                end: maxRevenue == 0 ? 0 : revenue / maxRevenue,
              ),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (_, value, __) => LinearProgressIndicator(
                minHeight: 8,
                backgroundColor: sand,
                color: gold,
                value: value,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
