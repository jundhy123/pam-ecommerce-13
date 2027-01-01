import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../cart/cart_database.dart';
import '../cart/cart_item.dart';
import '../cart/cart_page.dart' show rupiah;
import '../payment/payment_page.dart';
import '../profile_address/data/profile_address_service.dart';
import '../profile_address/presentation/pages/profile_address_page.dart';
import 'order_service.dart';

class CheckoutPage extends StatefulWidget {
  final String userId;
  final List<CartItem> items;
  const CheckoutPage({super.key, required this.userId, required this.items});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  // Harus sama dengan Order::COURIERS di server
  static const couriers = {'JNE': 15000, 'J&T': 18000, 'SiCepat': 16000};

  final _address = TextEditingController();
  final _profileAddressService = ProfileAddressService();
  List<Map<String, dynamic>> _savedAddresses = [];
  int? _selectedAddressId;
  bool _loadingAddresses = true;
  String? _addressLoadError;
  String _courier = 'JNE';
  bool _loading = false;

  int get _subtotal => widget.items.fold(0, (s, i) => s + i.subtotal);
  int get _shipping => couriers[_courier]!;

  @override
  void initState() {
    super.initState();
    _loadSavedAddresses();
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _loadSavedAddresses() async {
    try {
      final addresses = await _profileAddressService.getAddresses();
      if (!mounted) return;

      final defaultAddress = addresses
          .where((address) => address['is_default'] == true)
          .firstOrNull;

      setState(() {
        _savedAddresses = addresses;
        _selectedAddressId = defaultAddress?['id'] as int?;
        _loadingAddresses = false;
        _addressLoadError = null;
      });

      if (defaultAddress != null) {
        _address.text = defaultAddress['full_address']?.toString() ?? '';
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _addressLoadError = error.toString().replaceFirst('Exception: ', '');
        _loadingAddresses = false;
      });
    }
  }

  Future<void> _manageAddresses() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileAddressPage()),
    );
    await _loadSavedAddresses();
  }

  Future<void> _submit() async {
    if (_address.text.trim().isEmpty) {
      _msg('Alamat pengiriman wajib diisi.');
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
        MaterialPageRoute(builder: (_) => PaymentPage(order: order)),
      );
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
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          _sectionTitle('Ringkasan Produk'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(
                children: [
                  for (var idx = 0; idx < widget.items.length; idx++) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: sand,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.checkroom_outlined,
                              size: 19,
                              color: charcoal,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.items[idx].name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: ink,
                                  ),
                                ),
                                Text(
                                  '${widget.items[idx].qty} × ${rupiah(widget.items[idx].price)}',
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            rupiah(widget.items[idx].subtotal),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (idx < widget.items.length - 1)
                      const Divider(height: 1, color: line),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(child: _sectionTitle('Alamat Pengiriman')),
              TextButton.icon(
                onPressed: _manageAddresses,
                icon: const Icon(Icons.location_on_outlined, size: 17),
                label: const Text('Kelola'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_loadingAddresses)
                    const LinearProgressIndicator()
                  else if (_savedAddresses.isNotEmpty) ...[
                    DropdownButtonFormField<int>(
                      value: _selectedAddressId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Pilih alamat tersimpan',
                        prefixIcon: Icon(Icons.bookmark_border_rounded),
                      ),
                      items: [
                        for (final savedAddress in _savedAddresses)
                          DropdownMenuItem<int>(
                            value: savedAddress['id'] as int,
                            child: Text(
                              '${savedAddress['recipient_name']} — '
                              '${savedAddress['full_address']}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (addressId) {
                        if (addressId == null) return;
                        final selected = _savedAddresses.firstWhere(
                          (address) => address['id'] == addressId,
                        );
                        setState(() {
                          _selectedAddressId = addressId;
                          _address.text =
                              selected['full_address']?.toString() ?? '';
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                  ] else if (_addressLoadError != null) ...[
                    Text(
                      'Alamat tersimpan gagal dimuat. Isi alamat manual di bawah.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  TextField(
                    controller: _address,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Alamat lengkap pengiriman',
                      hintText: 'Jalan, nomor rumah, kecamatan, kota, kode pos',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          _sectionTitle('Jasa Pengiriman'),
          const SizedBox(height: 8),
          for (final e in couriers.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() => _courier = e.key),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: _courier == e.key ? charcoal : paper,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _courier == e.key ? gold : line,
                      width: _courier == e.key ? 1.4 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _courier == e.key
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: _courier == e.key ? gold : muted,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          e.key,
                          style: TextStyle(
                            color: _courier == e.key ? Colors.white : ink,
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                      Text(
                        rupiah(e.value),
                        style: TextStyle(
                          color: _courier == e.key ? gold : ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),

          _sectionTitle('Ringkasan Biaya'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _costRow('Subtotal Produk', rupiah(_subtotal)),
                  const SizedBox(height: 8),
                  _costRow('Ongkos Kirim ($_courier)', rupiah(_shipping)),
                  const Divider(height: 22),
                  _costRow(
                    'Total Pembayaran',
                    rupiah(_subtotal + _shipping),
                    bold: true,
                  ),
                ],
              ),
            ),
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
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Bayar',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                    Text(
                      rupiah(_subtotal + _shipping),
                      style: const TextStyle(
                        color: ink,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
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
                    : const Text('Buat Pesanan'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(
          color: ink,
          fontSize: 15,
          fontWeight: FontWeight.w800,
          letterSpacing: -.2,
        ),
      );

  Widget _costRow(String label, String value, {bool bold = false}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: bold ? ink : muted,
              fontSize: bold ? 15 : 13.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: ink,
              fontSize: bold ? 17 : 14,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
            ),
          ),
        ],
      );
}
