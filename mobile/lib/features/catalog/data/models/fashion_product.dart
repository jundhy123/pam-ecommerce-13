const fashionStyleNames = [
  'Y2K',
  'Streetwear',
  'Casual',
  'Formal',
  'Sporty',
  'Minimalist',
];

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
}

String rupiah(int value) {
  final digits = value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return 'Rp $digits';
}
