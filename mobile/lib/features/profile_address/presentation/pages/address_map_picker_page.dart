import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class AddressMapPickerPage extends StatefulWidget {
  const AddressMapPickerPage({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
    this.initialSearchQuery,
  });

  final double? initialLatitude;
  final double? initialLongitude;
  final String? initialSearchQuery;

  @override
  State<AddressMapPickerPage> createState() => _AddressMapPickerPageState();
}

class _AddressMapPickerPageState extends State<AddressMapPickerPage> {
  static const _fallbackCenter = LatLng(2.333, 99.066);

  final _mapController = MapController();
  final _searchController = TextEditingController();
  LatLng? _selectedPoint;
  List<Map<String, dynamic>> _searchResults = [];
  DateTime? _lastSearchAt;
  bool _searching = false;
  String? _searchError;

  LatLng get _initialCenter {
    final latitude = widget.initialLatitude;
    final longitude = widget.initialLongitude;

    if (latitude != null && longitude != null) {
      return LatLng(latitude, longitude);
    }

    return _fallbackCenter;
  }

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialSearchQuery?.trim() ?? '';

    final latitude = widget.initialLatitude;
    final longitude = widget.initialLongitude;

    if (latitude != null && longitude != null) {
      _selectedPoint = LatLng(latitude, longitude);
    }

    if (_searchController.text.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchAddress();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchAddress() async {
    final query = _searchController.text.trim();
    if (_searching) return;

    if (query.length < 3) {
      setState(() {
        _searchError = 'Ketik minimal 3 karakter untuk mencari alamat.';
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _searching = true;
      _searchError = null;
      _searchResults = [];
    });

    try {
      final previousSearch = _lastSearchAt;
      if (previousSearch != null) {
        final wait = const Duration(seconds: 1) -
            DateTime.now().difference(previousSearch);
        if (wait > Duration.zero) await Future<void>.delayed(wait);
      }

      _lastSearchAt = DateTime.now();
      final uri = Uri.https(
        'nominatim.openstreetmap.org',
        '/search',
        {
          'q': query,
          'format': 'jsonv2',
          'limit': '5',
          'addressdetails': '0',
        },
      );
      final response = await http.get(
        uri,
        headers: const {
          'Accept': 'application/json',
          'Accept-Language': 'id',
          'User-Agent': 'WFASH-PAM-Ecommerce/1.0',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Pencarian alamat gagal (${response.statusCode}).');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw Exception('Format hasil pencarian alamat tidak dikenali.');
      }

      final results = <Map<String, dynamic>>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final latitude = double.tryParse(item['lat']?.toString() ?? '');
        final longitude = double.tryParse(item['lon']?.toString() ?? '');
        if (latitude == null || longitude == null) continue;

        results.add({
          'latitude': latitude,
          'longitude': longitude,
          'name': item['display_name']?.toString() ?? 'Lokasi ditemukan',
        });
      }

      if (!mounted) return;
      if (results.isEmpty) {
        setState(() {
          _searchResults = [];
          _searchError = 'Alamat tidak ditemukan. Coba tambah nama kota.';
        });
        return;
      }

      setState(() {
        _searchResults = results;
        _searchError = null;
      });
      _selectResult(results.first);
    } catch (error) {
      if (mounted) {
        setState(() {
          _searchError = error.toString().replaceFirst('Exception: ', '');
          _searchResults = [];
        });
      }
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _selectResult(Map<String, dynamic> result) {
    final point = LatLng(
      result['latitude'] as double,
      result['longitude'] as double,
    );

    setState(() => _selectedPoint = point);
    _mapController.move(point, 16);
  }

  Future<void> _openOsmCopyright() async {
    final uri = Uri.parse('https://www.openstreetmap.org/copyright');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih titik alamat'),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _initialCenter,
              initialZoom: _selectedPoint == null ? 12 : 16,
              onTap: (tapPosition, point) {
                setState(() => _selectedPoint = point);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.pam_ecommerce_mobile',
              ),
              if (_selectedPoint != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _selectedPoint!,
                      width: 48,
                      height: 48,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                        size: 44,
                      ),
                    ),
                  ],
                ),
              RichAttributionWidget(
                alignment: AttributionAlignment.bottomRight,
                attributions: [
                  TextSourceAttribution(
                    '© OpenStreetMap contributors',
                    onTap: _openOsmCopyright,
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (_) => _searchAddress(),
                            decoration: const InputDecoration(
                              hintText: 'Cari alamat atau nama tempat',
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Cari alamat',
                          onPressed: _searching ? null : _searchAddress,
                          icon: _searching
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.search),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_searchError != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(_searchError!),
                    ),
                  ),
                if (_searchResults.isNotEmpty)
                  Card(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _searchResults.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final result = _searchResults[index];
                          return ListTile(
                            dense: true,
                            leading: const Icon(Icons.place_outlined),
                            title: Text(
                              result['name'] as String,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => _selectResult(result),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 84,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  _selectedPoint == null
                      ? 'Cari alamat atau ketuk titik di peta.'
                      : 'Titik dipilih: '
                          '${_selectedPoint!.latitude.toStringAsFixed(6)}, '
                          '${_selectedPoint!.longitude.toStringAsFixed(6)}',
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: FilledButton.icon(
              onPressed: _selectedPoint == null
                  ? null
                  : () => Navigator.pop(context, _selectedPoint),
              icon: const Icon(Icons.check),
              label: const Text('Gunakan titik ini'),
            ),
          ),
        ],
      ),
    );
  }
}
