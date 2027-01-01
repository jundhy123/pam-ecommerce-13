import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../data/profile_address_service.dart';
import 'address_map_picker_page.dart';

class ProfileAddressPage extends StatefulWidget {
  const ProfileAddressPage({super.key});

  @override
  State<ProfileAddressPage> createState() => _ProfileAddressPageState();
}

class _ProfileAddressPageState extends State<ProfileAddressPage> {
  final _service = ProfileAddressService();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  List<Map<String, dynamic>> _addresses = [];
  bool _loading = true;
  bool _savingProfile = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final profile = await _service.getProfile();
      final addresses = await _service.getAddresses();

      _nameController.text = profile['name']?.toString() ?? '';
      _phoneController.text = profile['phone']?.toString() ?? '';

      if (!mounted) return;
      setState(() {
        _addresses = addresses;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _savingProfile = true);

    try {
      await _service.updateProfile(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
      );

      if (mounted) _message('Profil berhasil disimpan.');
    } catch (error) {
      if (mounted) {
        _message(error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _editAddress([Map<String, dynamic>? address]) async {
    final recipient = TextEditingController(
      text: address?['recipient_name']?.toString() ?? '',
    );
    final phone = TextEditingController(
      text: address?['phone']?.toString() ?? '',
    );
    final fullAddress = TextEditingController(
      text: address?['full_address']?.toString() ?? '',
    );

    double? selectedLatitude = _toDouble(address?['latitude']);
    double? selectedLongitude = _toDouble(address?['longitude']);
    var isDefault = address?['is_default'] == true;
    String? formError;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(address == null ? 'Tambah alamat' : 'Ubah alamat'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: recipient,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nama penerima',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Nomor telepon',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: fullAddress,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Alamat lengkap',
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('Pilih titik di peta'),
                    onPressed: () async {
                      final point = await Navigator.of(dialogContext)
                          .push<LatLng>(
                        MaterialPageRoute(
                          builder: (_) => AddressMapPickerPage(
                            initialLatitude: selectedLatitude,
                            initialLongitude: selectedLongitude,
                            initialSearchQuery: fullAddress.text.trim(),
                          ),
                        ),
                      );

                      if (point == null) return;

                      setDialogState(() {
                        selectedLatitude = point.latitude;
                        selectedLongitude = point.longitude;
                        formError = null;
                      });
                    },
                  ),
                  if (selectedLatitude != null && selectedLongitude != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Titik tersimpan: '
                        '${selectedLatitude!.toStringAsFixed(6)}, '
                        '${selectedLongitude!.toStringAsFixed(6)}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Jadikan alamat utama'),
                    value: isDefault,
                    onChanged: (value) {
                      setDialogState(() => isDefault = value ?? false);
                    },
                  ),
                  if (formError != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (recipient.text.trim().isEmpty ||
                    phone.text.trim().isEmpty ||
                    fullAddress.text.trim().isEmpty) {
                  setDialogState(() {
                    formError = 'Nama, telepon, dan alamat wajib diisi.';
                  });
                  return;
                }

                Navigator.pop(dialogContext, true);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (saved != true) {
      recipient.dispose();
      phone.dispose();
      fullAddress.dispose();
      return;
    }

    try {
      if (address == null) {
        await _service.createAddress(
          recipientName: recipient.text.trim(),
          phone: phone.text.trim(),
          fullAddress: fullAddress.text.trim(),
          latitude: selectedLatitude,
          longitude: selectedLongitude,
          isDefault: isDefault,
        );
      } else {
        await _service.updateAddress(
          id: address['id'] as int,
          recipientName: recipient.text.trim(),
          phone: phone.text.trim(),
          fullAddress: fullAddress.text.trim(),
          latitude: selectedLatitude,
          longitude: selectedLongitude,
          isDefault: isDefault,
        );
      }

      await _load();
      if (mounted) _message('Alamat berhasil disimpan.');
    } catch (error) {
      if (mounted) {
        _message(error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      recipient.dispose();
      phone.dispose();
      fullAddress.dispose();
    }
  }

  Future<void> _deleteAddress(Map<String, dynamic> address) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus alamat?'),
        content: const Text('Alamat ini akan dihapus dari akunmu.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _service.deleteAddress(address['id'] as int);
      await _load();
      if (mounted) _message('Alamat berhasil dihapus.');
    } catch (error) {
      if (mounted) {
        _message(error.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return null;
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Profil & alamat'),
          actions: [
            IconButton(
              tooltip: 'Muat ulang',
              onPressed: _loading ? null : _load,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _load,
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        'Data profil',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nama',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Nomor telepon',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _savingProfile ? null : _saveProfile,
                        child: _savingProfile
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Simpan profil'),
                      ),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Alamat pengiriman',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          IconButton.filled(
                            tooltip: 'Tambah alamat',
                            onPressed: () => _editAddress(),
                            icon: const Icon(Icons.add_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_addresses.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('Belum ada alamat tersimpan.'),
                          ),
                        ),
                      for (final address in _addresses)
                        Card(
                          child: ListTile(
                            title: Text(
                              address['recipient_name']?.toString() ?? '',
                            ),
                            subtitle: Text(
                              '${address['phone'] ?? ''}\n'
                              '${address['full_address'] ?? ''}',
                            ),
                            isThreeLine: true,
                            leading: Icon(
                              address['is_default'] == true
                                  ? Icons.location_on
                                  : Icons.location_on_outlined,
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _editAddress(address);
                                } else if (value == 'delete') {
                                  _deleteAddress(address);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Ubah'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Hapus'),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
      );
}
