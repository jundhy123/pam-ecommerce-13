import 'package:flutter/foundation.dart';

import 'catalog_api_service.dart';
import '../models/fashion_product.dart';

class DemoCatalog extends ChangeNotifier {
  final _api = CatalogApiService();
  final categories = <String>['Kaos', 'Kemeja', 'Hoodie', 'Denim', 'Jaket'];
  final products = <FashionProduct>[
    const FashionProduct(
      id: 1,
      name: 'Essential White Tee',
      category: 'Kaos',
      price: 89000,
      stock: 18,
      weight: 250,
      size: 'M',
      color: 'Putih',
      image: 'tee.jpg',
      description: 'Kaos putih berbahan katun dengan potongan regular untuk pemakaian sehari-hari.',
      rating: 4.8,
    ),
    const FashionProduct(
      id: 2,
      name: 'Everyday Hoodie',
      style: 'Streetwear',
      category: 'Hoodie',
      price: 189000,
      stock: 8,
      weight: 600,
      size: 'L',
      color: 'Abu-abu',
      image: 'hoodie.jpg',
      description:
          'Hoodie nyaman dengan potongan santai dan tudung yang lebar.',
      rating: 4.7,
    ),
    const FashionProduct(
      id: 3,
      name: 'Classic Denim',
      style: 'Y2K',
      category: 'Denim',
      price: 249000,
      stock: 12,
      weight: 750,
      size: '32',
      color: 'Biru',
      image: 'denim.jpg',
      description: 'Celana denim potongan klasik dengan warna biru gelap.',
      rating: 4.6,
    ),
    const FashionProduct(
      id: 4,
      name: 'Chambray Shirt',
      style: 'Formal',
      category: 'Kemeja',
      price: 159000,
      stock: 10,
      weight: 350,
      size: 'M',
      color: 'Biru',
      image: 'shirt.jpg',
      description:
          'Kemeja lengan panjang dengan tekstur ringan untuk berbagai suasana.',
      rating: 4.9,
    ),
    const FashionProduct(
      id: 5,
      name: 'Cotton Tee Set',
      style: 'Y2K',
      category: 'Kaos',
      price: 119000,
      stock: 15,
      weight: 400,
      size: 'L',
      color: 'Aneka warna',
      image: 'basic.jpg',
      description: 'Set kaos katun dengan pilihan warna untuk koleksi harian.',
      rating: 4.5,
    ),
    const FashionProduct(
      id: 6,
      name: 'Denim Jacket',
      style: 'Streetwear',
      category: 'Jaket',
      price: 279000,
      stock: 6,
      weight: 800,
      size: 'L',
      color: 'Biru',
      image: 'fashion.jpg',
      description: 'Jaket denim dengan kerah klasik dan potongan kasual.',
      rating: 4.8,
    ),
    const FashionProduct(
      id: 7,
      name: 'Sport Training Tee',
      category: 'Kaos',
      style: 'Sporty',
      price: 129000,
      stock: 10,
      weight: 240,
      size: 'M',
      color: 'Putih',
      image: 'tee.jpg',
      description: 'Kaos latihan berpotongan ringan untuk aktivitas harian.',
      rating: 4.6,
    ),
    const FashionProduct(
      id: 8,
      name: 'Minimal Cotton Shirt',
      category: 'Kemeja',
      style: 'Minimalist',
      price: 169000,
      stock: 9,
      weight: 320,
      size: 'L',
      color: 'Biru',
      image: 'shirt.jpg',
      description: 'Kemeja katun dengan siluet sederhana dan kerah klasik.',
      rating: 4.7,
    ),
  ];
  final favorites = <int>{};
  final cart = <int, int>{};
  final reviews = <int, List<String>>{};
  int _nextId = 9;
  bool loadingRemote = false;
  bool apiConnected = false;
  String? remoteError;

  Future<void> loadFromApi() async {
    loadingRemote = true;
    remoteError = null;
    notifyListeners();

    try {
      final remoteCategories = await _api.getCategories();
      final remoteProducts = await _api.getAllCatalogProducts();

      categories
        ..clear()
        ..addAll(
          remoteCategories
              .map((category) => category['name']?.toString() ?? '')
              .where((name) => name.isNotEmpty),
        );
      products
        ..clear()
        ..addAll(remoteProducts.map(FashionProduct.fromApi));
      _nextId = products.fold<int>(
            1,
            (next, product) => product.id >= next ? product.id + 1 : next,
          );
      apiConnected = true;
    } catch (error) {
      apiConnected = false;
      remoteError = error.toString().replaceFirst('Exception: ', '');
    } finally {
      loadingRemote = false;
      notifyListeners();
    }
  }

  void addToCart(int id) {
    final product = products.where((p) => p.id == id).firstOrNull;
    if (product == null || (cart[id] ?? 0) >= product.stock) return;
    cart[id] = (cart[id] ?? 0) + 1;
    notifyListeners();
  }

  void removeFromCart(int id) {
    final quantity = cart[id] ?? 0;
    if (quantity <= 1) {
      cart.remove(id);
    } else {
      cart[id] = quantity - 1;
    }
    notifyListeners();
  }

  void toggleFavorite(int id) {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    notifyListeners();
  }

  void addReview(int id, int rating, String comment) {
    reviews.putIfAbsent(id, () => []).add('$rating/5 · $comment');
    notifyListeners();
  }

  void saveCategory(String name, {String? previous}) {
    final value = name.trim();
    if (value.isEmpty || categories.contains(value)) return;
    if (previous == null) {
      categories.add(value);
    } else {
      final index = categories.indexOf(previous);
      if (index < 0) return;
      categories[index] = value;
      for (var i = 0; i < products.length; i++) {
        final p = products[i];
        if (p.category == previous) {
          products[i] = FashionProduct(
            id: p.id,
            name: p.name,
            category: value,
            style: p.style,
            price: p.price,
            stock: p.stock,
            weight: p.weight,
            size: p.size,
            color: p.color,
            image: p.image,
            description: p.description,
            rating: p.rating,
          );
        }
      }
    }
    notifyListeners();
  }

  bool deleteCategory(String category) {
    if (products.any((p) => p.category == category)) return false;
    categories.remove(category);
    notifyListeners();
    return true;
  }

  void saveProduct(FashionProduct product) {
    final index = products.indexWhere((p) => p.id == product.id);
    if (index < 0) {
      products.add(product);
      _nextId++;
    } else {
      products[index] = product;
    }
    notifyListeners();
  }

  int get nextId => _nextId;

  void deleteProduct(int id) {
    products.removeWhere((p) => p.id == id);
    favorites.remove(id);
    cart.remove(id);
    reviews.remove(id);
    notifyListeners();
  }
}
