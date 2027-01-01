import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../catalog/data/repositories/catalog_api_service.dart';

class AdminCatalogPage extends StatefulWidget {
  const AdminCatalogPage({super.key});

  @override
  State<AdminCatalogPage> createState() => _AdminCatalogPageState();
}

class _AdminCatalogPageState extends State<AdminCatalogPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _api = CatalogApiService();
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _products = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _reload();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _api.getCategories(),
        _api.getAdminProducts(),
      ]);
      if (!mounted) return;
      setState(() {
        _categories = results[0] as List<Map<String, dynamic>>;
        _products = results[1] as List<Map<String, dynamic>>;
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

  Future<void> _editCategory([Map<String, dynamic>? category]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _CategoryEditorPage(category: category),
      ),
    );
    if (!mounted || saved != true) return;
    await _reload();
    if (mounted) _message('Kategori berhasil disimpan.');
  }

  Future<void> _deleteCategory(Map<String, dynamic> category) async {
    final confirmed = await _confirm(
      'Hapus kategori?',
      'Kategori ${category['name']} akan dihapus jika tidak memiliki produk.',
    );
    if (!confirmed) return;
    await _runAction(() => _api.deleteCategory(category['id'] as int));
  }

  Future<void> _editProduct([Map<String, dynamic>? product]) async {
    if (_categories.isEmpty) {
      _message('Tambahkan kategori terlebih dahulu.');
      return;
    }

    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: product?['name']?.toString());
    final description = TextEditingController(
      text: product?['description']?.toString(),
    );
    final price = TextEditingController(text: product?['price']?.toString());
    final stock = TextEditingController(text: product?['stock']?.toString());
    final weight = TextEditingController(text: product?['weight']?.toString());
    final size = TextEditingController(text: product?['size']?.toString());
    final color = TextEditingController(text: product?['color']?.toString());
    final currentCategory = product?['category'];
    int categoryId = currentCategory is Map
        ? currentCategory['id'] as int
        : _categories.first['id'] as int;
    XFile? photo;
    String? validationError;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(product == null ? 'Tambah produk' : 'Ubah produk'),
          content: SizedBox(
            width: 460,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: name,
                      decoration: const InputDecoration(labelText: 'Nama'),
                      validator: _required,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int>(
                      value: categoryId,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: [
                        for (final item in _categories)
                          DropdownMenuItem<int>(
                            value: item['id'] as int,
                            child: Text(item['name'].toString()),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => categoryId = value);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: description,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(labelText: 'Deskripsi'),
                      validator: _required,
                    ),
                    for (final field in [
                      (price, 'Harga (Rp)', 0),
                      (stock, 'Stok', 0),
                      (weight, 'Berat (gram)', 1),
                    ]) ...[
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: field.$1,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: field.$2),
                        validator: (value) {
                          final number = int.tryParse(value ?? '');
                          return number == null || number < field.$3
                              ? 'Masukkan angka minimal ${field.$3}.'
                              : null;
                        },
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: size,
                      decoration: const InputDecoration(labelText: 'Ukuran'),
                      validator: _required,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: color,
                      decoration: const InputDecoration(labelText: 'Warna'),
                      validator: _required,
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final result = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 82,
                        );
                        if (result != null) {
                          setDialogState(() => photo = result);
                        }
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(
                        photo?.name ??
                            (product == null
                                ? 'Pilih gambar produk'
                                : 'Ganti gambar produk'),
                      ),
                    ),
                    if (validationError != null)
                      Text(
                        validationError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                  ],
                ),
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
                if (formKey.currentState?.validate() != true) {
                  setDialogState(() => validationError = 'Periksa data produk.');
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

    if (saved == true) {
      await _runAction(() => _api.saveProduct(
            id: product?['id'] as int?,
            categoryId: categoryId,
            name: name.text,
            description: description.text,
            price: int.parse(price.text),
            stock: int.parse(stock.text),
            weight: int.parse(weight.text),
            size: size.text,
            color: color.text,
            image: photo == null ? null : File(photo!.path),
          ));
    }
    for (final controller in [name, description, price, stock, weight, size, color]) {
      controller.dispose();
    }
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Wajib diisi.' : null;

  Future<bool> _confirm(String title, String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(title),
            content: Text(message),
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
        ) ??
        false;
  }

  Future<void> _deleteProduct(Map<String, dynamic> product) async {
    final confirmed = await _confirm(
      'Hapus produk?',
      'Produk ${product['name']} akan dihapus.',
    );
    if (!confirmed) return;
    await _runAction(() => _api.deleteProduct(product['id'] as int));
  }

  Future<void> _runAction(Future<void> Function() action) async {
    try {
      await action();
      await _reload();
      if (mounted) _message('Perubahan berhasil disimpan.');
    } catch (error) {
      if (mounted) {
        _message(error.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Kelola katalog'),
          bottom: TabBar(
            controller: _tabController,
            tabs: [
              const Tab(text: 'Kategori'),
              const Tab(text: 'Produk'),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Muat ulang',
              onPressed: _loading ? null : _reload,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: Stack(
          children: [
            IgnorePointer(
              ignoring: _loading || _error != null,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildCategories(),
                  _buildProducts(),
                ],
              ),
            ),
            if (_loading)
              Positioned.fill(
                child: ColoredBox(
                  color: Theme.of(context)
                      .scaffoldBackgroundColor
                      .withValues(alpha: .88),
                  child: const Center(child: CircularProgressIndicator()),
                ),
              )
            else if (_error != null)
              Positioned.fill(
                child: ColoredBox(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_error!, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _reload,
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
    );
  }

  Widget _buildCategories() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: () => _editCategory(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah kategori'),
            ),
          ),
          if (_categories.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Belum ada kategori.'),
              ),
            ),
          for (final category in _categories)
            Card(
              child: ListTile(
                title: Text(category['name']?.toString() ?? ''),
                subtitle: Text(category['description']?.toString() ?? ''),
                trailing: PopupMenuButton<String>(
                  onSelected: (action) {
                    if (action == 'edit') _editCategory(category);
                    if (action == 'delete') _deleteCategory(category);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Ubah')),
                    PopupMenuItem(value: 'delete', child: Text('Hapus')),
                  ],
                ),
              ),
            ),
        ],
      );

  Widget _buildProducts() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: () => _editProduct(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah produk'),
            ),
          ),
          if (_products.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Belum ada produk.'),
              ),
            ),
          for (final product in _products)
            Card(
              child: ListTile(
                leading: product['image_url'] == null
                    ? const Icon(Icons.checkroom_outlined)
                    : Image.network(
                        product['image_url'].toString().replaceFirst(
                              'http://localhost',
                              'http://10.0.2.2',
                            ),
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.broken_image_outlined),
                      ),
                title: Text(product['name']?.toString() ?? ''),
                subtitle: Text(
                  '${product['category'] is Map ? product['category']['name'] : ''} · '
                  'Rp ${product['price']} · Stok ${product['stock']}',
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (action) {
                    if (action == 'edit') _editProduct(product);
                    if (action == 'delete') _deleteProduct(product);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Ubah')),
                    PopupMenuItem(value: 'delete', child: Text('Hapus')),
                  ],
                ),
              ),
            ),
        ],
      );
}

class _CategoryEditorPage extends StatefulWidget {
  const _CategoryEditorPage({this.category});

  final Map<String, dynamic>? category;

  @override
  State<_CategoryEditorPage> createState() => _CategoryEditorPageState();
}

class _CategoryEditorPageState extends State<_CategoryEditorPage> {
  final _api = CatalogApiService();
  late final TextEditingController _name;
  late final TextEditingController _description;
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
      text: widget.category?['name']?.toString() ?? '',
    );
    _description = TextEditingController(
      text: widget.category?['description']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_formKey.currentState?.validate() != true) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _api.saveCategory(
        id: widget.category?['id'] as int?,
        name: _name.text,
        description: _description.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(
            widget.category == null ? 'Tambah kategori' : 'Ubah kategori',
          ),
          actions: [
            TextButton(
              onPressed: _saving ? null : _save,
              child: const Text('Simpan'),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nama kategori'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _description,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              if (_saving) ...[
                const SizedBox(height: 16),
                const LinearProgressIndicator(),
              ],
            ],
          ),
        ),
      );
}
