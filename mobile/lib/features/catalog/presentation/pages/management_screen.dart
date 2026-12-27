import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/fashion_product.dart';
import '../../data/repositories/demo_catalog.dart';

class ManagementScreen extends StatelessWidget {
  const ManagementScreen({super.key, required this.catalog});
  final DemoCatalog catalog;

  Future<void> editCategory(BuildContext context, [String? previous]) async {
    final controller = TextEditingController(text: previous);
    String? error;
    final result = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(previous == null ? 'Tambah kategori' : 'Ubah kategori'),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: 'Nama kategori',
              errorText: error,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isEmpty ||
                    (name != previous && catalog.categories.contains(name))) {
                  setDialogState(
                    () => error = 'Nama wajib diisi dan harus unik.',
                  );
                } else {
                  Navigator.pop(context, name);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (result != null) catalog.saveCategory(result, previous: previous);
    controller.dispose();
  }

  Future<void> editProduct(
    BuildContext context, [
    FashionProduct? product,
  ]) async {
    if (catalog.categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Buat kategori terlebih dahulu.')),
      );
      return;
    }
    final form = GlobalKey<FormState>();
    final name = TextEditingController(text: product?.name);
    final description = TextEditingController(text: product?.description);
    final price = TextEditingController(text: product?.price.toString());
    final stock = TextEditingController(text: product?.stock.toString());
    final weight = TextEditingController(text: product?.weight.toString());
    final size = TextEditingController(text: product?.size);
    final color = TextEditingController(text: product?.color);
    var category = product?.category ?? catalog.categories.first;
    var style = product?.style ?? 'Casual';
    var image = product?.image ?? 'tee.jpg';
    final result = await showDialog<FashionProduct>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(product == null ? 'Tambah produk' : 'Ubah produk'),
          content: SizedBox(
            width: 400,
            child: Form(
              key: form,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextFormField(
                      controller: name,
                      decoration: const InputDecoration(
                        labelText: 'Nama produk',
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: [
                        for (final c in catalog.categories)
                          DropdownMenuItem(value: c, child: Text(c)),
                      ],
                      onChanged: (value) =>
                          setDialogState(() => category = value!),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: style,
                      decoration: const InputDecoration(labelText: 'Gaya'),
                      items: [
                        for (final s in fashionStyleNames)
                          DropdownMenuItem(value: s, child: Text(s)),
                      ],
                      onChanged: (value) =>
                          setDialogState(() => style = value!),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: description,
                      decoration: const InputDecoration(labelText: 'Deskripsi'),
                      validator: _required,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 10),
                    for (final field in [
                      (price, 'Harga (Rp)'),
                      (stock, 'Stok'),
                      (weight, 'Berat (gram)'),
                    ]) ...[
                      TextFormField(
                        controller: field.$1,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: field.$2),
                        validator: (v) =>
                            int.tryParse(v ?? '') == null ||
                                int.parse(v!) <
                                    (field.$2 == 'Berat (gram)' ? 1 : 0)
                            ? 'Masukkan angka yang valid'
                            : null,
                      ),
                      const SizedBox(height: 10),
                    ],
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
                    DropdownButtonFormField<String>(
                      initialValue: image,
                      decoration: const InputDecoration(labelText: 'Foto demo'),
                      items: [
                        for (final file in [
                          'tee.jpg',
                          'hoodie.jpg',
                          'denim.jpg',
                          'shirt.jpg',
                          'basic.jpg',
                          'fashion.jpg',
                        ])
                          DropdownMenuItem(value: file, child: Text(file)),
                      ],
                      onChanged: (value) =>
                          setDialogState(() => image = value!),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) {
                  Navigator.pop(
                    context,
                    FashionProduct(
                      id: product?.id ?? catalog.nextId,
                      name: name.text.trim(),
                      category: category,
                      style: style,
                      description: description.text.trim(),
                      price: int.parse(price.text),
                      stock: int.parse(stock.text),
                      weight: int.parse(weight.text),
                      size: size.text.trim(),
                      color: color.text.trim(),
                      image: image,
                      rating: product?.rating ?? 0,
                    ),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (result != null) catalog.saveProduct(result);
    for (final c in [name, description, price, stock, weight, size, color]) {
      c.dispose();
    }
  }

  static String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Wajib diisi' : null;

  Future<bool> confirmDelete(BuildContext context, String name) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Hapus data?'),
          content: Text('$name akan dihapus dari data demo.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus'),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Kelola koleksi',
                style: TextStyle(fontFamily: 'serif', fontSize: 30, color: ink),
              ),
              Text(
                'Mode demo · perubahan tersimpan selama sesi ini.',
                style: TextStyle(color: ink.withValues(alpha: .7)),
              ),
            ],
          ),
        ),
        const TabBar(
          tabs: [
            Tab(text: 'Kategori'),
            Tab(text: 'Produk'),
          ],
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: catalog,
            builder: (context, _) => TabBarView(
              children: [
                _manageList(
                  context,
                  'Tambah kategori',
                  () => editCategory(context),
                  [
                    for (final c in catalog.categories)
                      ListTile(
                        title: Text(c),
                        leading: const Icon(Icons.category_outlined),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Ubah',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => editCategory(context, c),
                            ),
                            IconButton(
                              tooltip: 'Hapus',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                if (await confirmDelete(context, c) &&
                                    context.mounted &&
                                    !catalog.deleteCategory(c)) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Kategori masih memiliki produk.',
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                _manageList(
                  context,
                  'Tambah produk',
                  () => editProduct(context),
                  [
                    for (final p in catalog.products)
                      ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            'assets/images/${p.image}',
                            width: 48,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(p.name),
                        subtitle: Text('${rupiah(p.price)} · Stok ${p.stock}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Ubah',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => editProduct(context, p),
                            ),
                            IconButton(
                              tooltip: 'Hapus',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                if (await confirmDelete(context, p.name)) {
                                  catalog.deleteProduct(p.id);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _manageList(
    BuildContext context,
    String label,
    VoidCallback onAdd,
    List<Widget> items,
  ) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
    children: [
      FilledButton.icon(
        onPressed: onAdd,
        icon: const Icon(Icons.add_rounded),
        label: Text(label),
      ),
      const SizedBox(height: 12),
      ...items,
    ],
  );
}
