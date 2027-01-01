const fashionStyleNames = [
  'Y2K',
  'Streetwear',
  'Casual',
  'Formal',
  'Sporty',
  'Minimalist',
];

int _parseInt(dynamic value, [int fallback = 0]) {
  if (value is num) return value.toInt();
  if (value is String) {
    final parsed = num.tryParse(value);
    if (parsed != null) return parsed.toInt();
  }
  return fallback;
}

double _parseDouble(dynamic value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  if (value is String) {
    final parsed = double.tryParse(value);
    if (parsed != null) return parsed;
  }
  return fallback;
}

class FashionProduct {
  const FashionProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.weight,
    required this.size,
    required this.color,
    required this.image,
    required this.description,
    this.style = 'Casual',
    this.rating = 0,
    this.unitsSold = 0,
  });

  final int id;
  final String name;
  final String category;
  final int price;
  final int stock;
  final int weight;
  final String size;
  final String color;
  final String image;
  final String description;
  final String style;
  final double rating;
  final int unitsSold;

  factory FashionProduct.fromApi(Map<String, dynamic> json) {
    final categoryData = json['category'];
    final categoryName = categoryData is Map
        ? categoryData['name']?.toString()
        : json['category_name']?.toString();
    var imageUrl = json['image_url']?.toString();
    if (imageUrl != null && imageUrl.isNotEmpty) {
      imageUrl = imageUrl.replaceFirst('http://localhost', 'http://10.0.2.2');
    }

    return FashionProduct(
      id: _parseInt(json['id']),
      name: json['name']?.toString() ?? 'Produk',
      category: categoryName ?? 'Lainnya',
      price: _parseInt(json['price']),
      stock: _parseInt(json['stock']),
      weight: _parseInt(json['weight'], 1),
      size: json['size']?.toString() ?? '-',
      color: json['color']?.toString() ?? '-',
      image: imageUrl?.isNotEmpty == true ? imageUrl! : 'tee.jpg',
      description: json['description']?.toString() ?? '',
      rating: _parseDouble(json['reviews_avg_rating']),
      unitsSold: _parseInt(json['units_sold']),
    );
  }
}

String rupiah(int value) {
  final digits = value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return 'Rp $digits';
}
