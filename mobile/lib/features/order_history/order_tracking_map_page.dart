import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/wfash_popup.dart';

/// Shopee-style live package tracking map using flutter_map (OpenStreetMap).
class OrderTrackingMapPage extends StatefulWidget {
  const OrderTrackingMapPage({super.key, required this.order});

  final Map<String, dynamic> order;

  @override
  State<OrderTrackingMapPage> createState() => _OrderTrackingMapPageState();
}

class _OrderTrackingMapPageState extends State<OrderTrackingMapPage>
    with TickerProviderStateMixin {
  // Default route around North Sumatra / Lake Toba / Medan logistics corridor
  static const _origin = LatLng(3.5952, 98.6722); // WFASH Hub Medan
  static const _hub1 = LatLng(3.3204, 99.1620); // Transit Tebing Tinggi
  static const _hub2 = LatLng(2.9600, 99.0600); // Transit Pematangsiantar
  static const _destination = LatLng(2.3834, 99.1486); // Tujuan Laguboti / Toba

  late final AnimationController _pulseController;
  late final AnimationController _moveController;

  List<LatLng> get _fullRoute => const [_origin, _hub1, _hub2, _destination];

  String get _status => widget.order['status']?.toString() ?? 'Diproses';

  double get _progress => switch (_status) {
        'Menunggu Pembayaran' => 0.0,
        'Menunggu Verifikasi' => 0.0,
        'Diproses' => 0.14,
        'Dikirim' => 0.62,
        'Selesai' => 1.0,
        'Dibatalkan' => 0.0,
        _ => 0.1,
      };

  String get _etaLabel => switch (_status) {
        'Menunggu Pembayaran' => 'Menunggu pembayaran sebelum dikirim',
        'Menunggu Verifikasi' => 'Menunggu verifikasi bukti transfer admin',
        'Diproses' => 'Paket sedang dikemas di WFASH Hub Medan',
        'Dikirim' => 'Estimasi tiba 1–2 hari kerja',
        'Selesai' => 'Paket telah diterima di alamat tujuan',
        'Dibatalkan' => 'Pengiriman dibatalkan',
        _ => 'Status pengiriman diperbarui secara berkala',
      };

  String get _locationLabel => switch (_status) {
        'Menunggu Pembayaran' => 'WFASH Hub Medan (Menunggu Bayar)',
        'Menunggu Verifikasi' => 'WFASH Hub Medan (Verifikasi)',
        'Diproses' => 'WFASH Hub Medan (Sedang Dikemas)',
        'Dikirim' => 'Transit Hub Pematangsiantar',
        'Selesai' => 'Alamat Tujuan Pelanggan',
        'Dibatalkan' => 'Dibatalkan',
        _ => 'WFASH Hub Medan',
      };

  LatLng _interpolateRoute(double t) {
    final pts = _fullRoute;
    if (t <= 0) return pts.first;
    if (t >= 1) return pts.last;
    final scaled = t * (pts.length - 1);
    final idx = scaled.floor();
    final frac = scaled - idx;
    final a = pts[idx];
    final b = pts[idx + 1];
    return LatLng(
      a.latitude + (b.latitude - a.latitude) * frac,
      a.longitude + (b.longitude - a.longitude) * frac,
    );
  }

  List<LatLng> _completedRoute(double t) {
    final pts = _fullRoute;
    if (t <= 0) return [pts.first];
    if (t >= 1) return pts;
    final scaled = t * (pts.length - 1);
    final idx = scaled.floor();
    return [...pts.sublist(0, idx + 1), _interpolateRoute(t)];
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
    _moveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _moveController.dispose();
    super.dispose();
  }

  Future<void> _copyResi(String resi) async {
    await Clipboard.setData(ClipboardData(text: resi));
    if (!mounted) return;
    await showWfashFeedback(
      context: context,
      title: 'Nomor Resi Disalin',
      message: 'Resi $resi telah disalin ke clipboard.',
      tone: WfashPopupTone.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final resi = order['tracking_number']?.toString();
    final courier = order['courier']?.toString() ?? 'Kurir WFASH';
    final address = order['shipping_address']?.toString() ?? '-';
    final histories = order['status_histories'] as List? ?? const [];

    return Scaffold(
      body: Stack(
        children: [
          // Interactive map
          AnimatedBuilder(
            animation: Listenable.merge([_moveController, _pulseController]),
            builder: (context, _) {
              final animatedT = Curves.easeInOutCubic.transform(_moveController.value) * _progress;
              final currentPos = _interpolateRoute(animatedT);
              final donePts = _completedRoute(animatedT);

              return FlutterMap(
                options: const MapOptions(
                  initialCenter: LatLng(3.02, 98.96),
                  initialZoom: 8.6,
                  minZoom: 5,
                  maxZoom: 18,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.wfash.pam_ecommerce',
                  ),
                  PolylineLayer(
                    polylines: [
                      // Remaining full route
                      Polyline(
                        points: _fullRoute,
                        strokeWidth: 4.5,
                        color: const Color(0xff9e988e),
                        pattern: StrokePattern.dashed(segments: const [10, 8]),
                      ),
                      // Completed route
                      if (donePts.length >= 2)
                        Polyline(
                          points: donePts,
                          strokeWidth: 5.5,
                          color: charcoal,
                        ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      // Origin Hub
                      Marker(
                        point: _origin,
                        width: 44,
                        height: 44,
                        child: _MapPin(
                          icon: Icons.storefront_rounded,
                          color: charcoal,
                          iconColor: gold,
                          label: 'WFASH',
                        ),
                      ),
                      // Destination
                      Marker(
                        point: _destination,
                        width: 44,
                        height: 44,
                        child: const _MapPin(
                          icon: Icons.home_rounded,
                          color: Color(0xff276749),
                          iconColor: Colors.white,
                          label: 'Tujuan',
                        ),
                      ),
                      // Animated Courier Marker
                      Marker(
                        point: currentPos,
                        width: 68,
                        height: 68,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 28 + 34 * _pulseController.value,
                              height: 28 + 34 * _pulseController.value,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: gold.withValues(
                                  alpha: (1 - _pulseController.value) * .45,
                                ),
                              ),
                            ),
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: _status == 'Selesai'
                                    ? const Color(0xff276749)
                                    : gold,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: .28),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                _status == 'Selesai'
                                    ? Icons.check_rounded
                                    : Icons.local_shipping_rounded,
                                color: _status == 'Selesai'
                                    ? Colors.white
                                    : ink,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),

          // Floating Glass Top Bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: paper.withValues(alpha: .88),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .1),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Lacak Paket #${order['id']}',
                                style: const TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15.5,
                                ),
                              ),
                              Text(
                                _locationLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OrderStatusBadge(status: _status, compact: true),
                        const SizedBox(width: 6),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Shopee-style Bottom Tracking Sheet
          DraggableScrollableSheet(
            initialChildSize: 0.36,
            minChildSize: 0.24,
            maxChildSize: 0.72,
            builder: (context, scrollController) => Container(
              decoration: BoxDecoration(
                color: paper,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .16),
                    blurRadius: 28,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: line,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: tintSky,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xffc9dcf0),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: terracotta.withValues(alpha: .14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.local_shipping_rounded,
                            color: terracotta,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _etaLabel,
                                style: const TextStyle(
                                  color: cocoa,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                resi != null && resi.isNotEmpty
                                    ? '$courier · Resi: $resi'
                                    : courier,
                                style: const TextStyle(
                                  color: paprikaDeep,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (resi != null && resi.isNotEmpty)
                          IconButton(
                            tooltip: 'Salin resi',
                            onPressed: () => _copyResi(resi),
                            icon: const Icon(Icons.copy_rounded, color: paprikaDeep, size: 19),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on_rounded, size: 18, color: Color(0xff276749)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Tujuan: $address',
                          style: const TextStyle(
                            color: ink,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  const Text(
                    'Riwayat Perjalanan Paket',
                    style: TextStyle(
                      color: ink,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (histories.isEmpty)
                    _RouteStep(
                      title: _status,
                      subtitle: _locationLabel,
                      isLatest: true,
                      isLast: true,
                    )
                  else
                    for (var i = histories.length - 1; i >= 0; i--)
                      _RouteStep(
                        title: histories[i]['status']?.toString() ?? '',
                        subtitle: [
                          histories[i]['note']?.toString(),
                          histories[i]['created_at']?.toString(),
                        ]
                            .whereType<String>()
                            .where((v) => v.isNotEmpty)
                            .join(' · '),
                        isLatest: i == histories.length - 1,
                        isLast: i == 0,
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: iconColor, size: 20),
      );
}

class _RouteStep extends StatelessWidget {
  const _RouteStep({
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
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 13,
                  height: 13,
                  margin: const EdgeInsets.only(top: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isLatest ? gold : line,
                    border: Border.all(
                      color: isLatest ? charcoal : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                if (!isLast) Expanded(child: Container(width: 2, color: line)),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: isLatest ? ink : muted,
                        fontWeight: isLatest ? FontWeight.w800 : FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}
